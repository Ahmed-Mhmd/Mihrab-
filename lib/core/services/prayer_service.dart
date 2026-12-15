import 'dart:async';
import 'dart:ui' show Locale;

import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hijri/hijri_calendar.dart';

import '../models/day_times.dart';
import 'aladhan_api.dart';
import 'hive_service.dart';

class PrayerSlot {
  final String name;
  final DateTime start;

  final DateTime? end;

  final bool approximate;

  final bool secondary;

  const PrayerSlot(
    this.name,
    this.start, {
    this.end,
    this.approximate = false,
    this.secondary = false,
  });
}

class PrayerService {
  PrayerService._();
  static final PrayerService instance = PrayerService._();

  static const _defaultCity = 'قرنفيل، مصر';

  static const _duhaAfterSunrise = Duration(minutes: 20);
  static const _witrAfterIsha = Duration(minutes: 30);

  Coordinates? _coordinates;
  String _city = _defaultCity;

  final Map<String, DayTimes> _apiTimes = <String, DayTimes>{};
  final AladhanApi _api = AladhanApi();

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  Coordinates? get coordinates => _coordinates;
  String get city => _city;

  Future<void> init() async {
    HijriCalendar.language = 'ar';
    _city = HiveService.instance.city ?? _defaultCity;

    final lat = HiveService.instance.latitude;
    final lon = HiveService.instance.longitude;
    if (lat != null && lon != null) {
      _coordinates = Coordinates(lat, lon);
    } else {
      await refreshLocation().timeout(
        const Duration(seconds: 25),
        onTimeout: () => throw const LocationFailure(
          'مش قادرين نجيب موقعك. اتأكد إن الـ GPS شغال واضغط على شريط الموقع تاني.',
        ),
      );
    }

    unawaited(refreshCity());
  }

  Future<Coordinates> ensureCoordinates() async {
    final cached = _coordinates;
    if (cached != null) return cached;

    final lat = HiveService.instance.latitude;
    final lon = HiveService.instance.longitude;
    if (lat != null && lon != null) {
      _coordinates = Coordinates(lat, lon);
      return _coordinates!;
    }
    return refreshLocation();
  }

  Future<Coordinates> refreshLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure('خدمة الموقع مقفولة في الجهاز');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationFailure('محتاجين إذن الموقع عشان نحسب المواقيت');
    }

    Position? found;
    try {
      found = await Geolocator.getLastKnownPosition();
    } catch (_) {
      found = null;
    }

    if (found == null) {
      try {
        found = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 15),
          ),
        );
      } catch (_) {
        found = null;
      }
    }

    final position = found;
    if (position == null) {
      throw const LocationFailure(
        'مش قادرين نحدد موقعك. اتأكد إن الـ GPS شغال وجرب تاني.',
      );
    }

    await HiveService.instance.saveLocation(
      position.latitude,
      position.longitude,
    );

    _coordinates = Coordinates(position.latitude, position.longitude);
    await _clearTimesCache();
    return _coordinates!;
  }

  Future<void> refreshCity() async {
    final coords = _coordinates;
    if (coords == null) return;
    try {
      final marks = await Geocoding().placemarkFromCoordinates(
        coords.latitude,
        coords.longitude,
        locale: const Locale('ar', 'EG'),
      );
      if (marks.isEmpty) return;
      final place = marks.first;
      final area = (place.subLocality?.isNotEmpty ?? false)
          ? place.subLocality
          : place.locality;
      final parts = <String>[
        if (area != null && area.isNotEmpty) area,
        if (place.country != null && place.country!.isNotEmpty) place.country!,
      ];
      if (parts.isEmpty) return;
      final label = parts.join('، ');
      _city = label;
      await HiveService.instance.saveCity(label);
    } catch (e) {
      debugPrint('geocoding: $e');
    }
  }

  Future<void> loadTimes() async {
    final coords = _coordinates;
    if (coords == null) return;

    final now = DateTime.now();
    final days = <DateTime>[now, now.add(const Duration(days: 1))];

    for (final day in days) {
      final key = _dayKey(day);
      if (_apiTimes.containsKey(key)) continue;
      final cached = HiveService.instance.dayTimes(key);
      if (cached != null) _apiTimes[key] = cached;
    }

    try {
      for (final day in days) {
        final fresh = await _api.fetchDay(
          latitude: coords.latitude,
          longitude: coords.longitude,
          date: day,
          method: HiveService.instance.calculationMethod,
        );
        _apiTimes[_dayKey(day)] = fresh;
        await HiveService.instance.saveDayTimes(_dayKey(day), fresh);
      }
    } catch (e) {
      debugPrint('aladhan: $e');
    }
  }

  Future<void> _clearTimesCache() async {
    _apiTimes.clear();
    await HiveService.instance.clearDayTimes();
  }

  _DayPrayers _dayPrayers(DateTime day) {
    final api = _apiTimes[_dayKey(day)];
    if (api != null) {
      return _DayPrayers(
        fajr: _at(day, api.fajr),
        sunrise: _at(day, api.sunrise),
        dhuhr: _at(day, api.dhuhr),
        asr: _at(day, api.asr),
        maghrib: _at(day, api.maghrib),
        isha: _at(day, api.isha),
      );
    }

    final params = CalculationMethod.egyptian.getParameters();
    final t = PrayerTimes(_coordinates!, DateComponents.from(day), params);
    return _DayPrayers(
      fajr: t.fajr,
      sunrise: t.sunrise,
      dhuhr: t.dhuhr,
      asr: t.asr,
      maghrib: t.maghrib,
      isha: t.isha,
    );
  }

  DateTime _at(DateTime day, String hhmm) {
    final parts = hhmm.split(':');
    final hour = int.tryParse(parts.first) ?? 0;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return DateTime(day.year, day.month, day.day, hour, minute);
  }

  Future<void> refreshAll() async {
    await refreshLocation();
    await refreshCity();
  }

  static DateTime _ceilMinute(DateTime t) {
    final hasPart = t.second > 0 || t.millisecond > 0 || t.microsecond > 0;
    final base = DateTime(t.year, t.month, t.day, t.hour, t.minute);
    return hasPart ? base.add(const Duration(minutes: 1)) : base;
  }

  bool isNight([DateTime? now]) {
    final t = now ?? DateTime.now();
    final slots = slotsFor(t);
    if (slots.isEmpty) return false;
    final fajr = slots.firstWhere((s) => s.name == 'الفجر').start;
    final maghrib = slots.firstWhere((s) => s.name == 'المغرب').start;
    return t.isAfter(maghrib) || t.isBefore(fajr);
  }

  List<PrayerSlot> slotsFor(DateTime day) {
    if (_coordinates == null) return const <PrayerSlot>[];

    final times = _dayPrayers(day);
    final tomorrow = _dayPrayers(day.add(const Duration(days: 1)));

    final night = tomorrow.fajr.difference(times.maghrib);
    final third = Duration(microseconds: night.inMicroseconds ~/ 3);
    final half = Duration(microseconds: night.inMicroseconds ~/ 2);
    final twoThirds = Duration(microseconds: night.inMicroseconds * 2 ~/ 3);

    return <PrayerSlot>[
      PrayerSlot('الفجر', times.fajr),
      PrayerSlot('الشروق', times.sunrise, approximate: true, secondary: true),
      PrayerSlot(
        'الضحى',
        times.sunrise.add(_duhaAfterSunrise),
        approximate: true,
        secondary: true,
      ),
      PrayerSlot('الظهر', times.dhuhr),
      PrayerSlot('العصر', times.asr),
      PrayerSlot('المغرب', times.maghrib),
      PrayerSlot('العشاء', times.isha),
      PrayerSlot(
        'الثلث الأول - من الليل',
        _ceilMinute(times.maghrib.add(third)),
        approximate: true,
        secondary: true,
      ),
      PrayerSlot(
        'منتصف الليل',
        _ceilMinute(times.maghrib.add(half)),
        approximate: true,
        secondary: true,
      ),
      PrayerSlot(
        'القيام - الثلث الأخير',
        _ceilMinute(times.maghrib.add(twoThirds)),
        approximate: true,
        secondary: true,
      ),
      PrayerSlot(
        'صلاة الوتر',
        times.isha.add(_witrAfterIsha),
        end: tomorrow.fajr,
        approximate: true,
        secondary: true,
      ),
    ];
  }

  PrayerSlot nextMain([DateTime? now]) {
    final current = now ?? DateTime.now();
    for (final slot in slotsFor(current)) {
      if (!slot.secondary && slot.start.isAfter(current)) return slot;
    }
    return slotsFor(current.add(const Duration(days: 1))).first;
  }

  PrayerSlot previousMain([DateTime? now]) {
    final current = now ?? DateTime.now();
    PrayerSlot? last;
    for (final slot in slotsFor(current)) {
      if (slot.secondary || slot.start.isAfter(current)) continue;
      last = slot;
    }
    if (last != null) return last;
    final yesterday =
        slotsFor(current.subtract(const Duration(days: 1)));
    return yesterday.lastWhere((s) => !s.secondary);
  }

  static String formatRemaining(Duration d) {
    final left = d.isNegative ? Duration.zero : d;
    final h = left.inHours.toString().padLeft(2, '0');
    final m = (left.inMinutes % 60).toString().padLeft(2, '0');
    final s = (left.inSeconds % 60).toString().padLeft(2, '0');
    final text = '$h:$m:$s';
    return HiveService.instance.arabicNumbers ? toArabicDigits(text) : text;
  }

  static String formatClock(DateTime t) {
    final hive = HiveService.instance;
    String text;
    if (hive.use12Hour) {
      final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
      final minute = t.minute.toString().padLeft(2, '0');
      final suffix = t.hour < 12 ? 'ص' : 'م';
      text = '$hour:$minute $suffix';
    } else {
      final hour = t.hour.toString().padLeft(2, '0');
      final minute = t.minute.toString().padLeft(2, '0');
      text = '$hour:$minute';
    }
    return hive.arabicNumbers ? toArabicDigits(text) : text;
  }

  static String toArabicDigits(String input) {
    const western = '0123456789';
    const eastern = '٠١٢٣٤٥٦٧٨٩';
    var out = input;
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(western[i], eastern[i]);
    }
    return out;
  }

  static const List<String> _weekdays = <String>[
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _months = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  String hijriLabel([DateTime? date]) {
    final day = date ?? DateTime.now();
    final hive = HiveService.instance;

    if (!hive.showHijri) {
      final text =
          '${_weekdays[day.weekday - 1]}، ${day.day} ${_months[day.month - 1]} ${day.year}';
      return hive.arabicNumbers ? toArabicDigits(text) : text;
    }

    final h = HijriCalendar.fromDate(day);
    final text = '${h.getDayName()}، ${h.hDay} ${h.getLongMonthName()} ${h.hYear}';
    return hive.arabicNumbers ? toArabicDigits(text) : text;
  }
}

class _DayPrayers {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  const _DayPrayers({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });
}

class LocationFailure implements Exception {
  final String message;
  const LocationFailure(this.message);

  @override
  String toString() => message;
}
