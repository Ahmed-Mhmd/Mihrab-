import 'package:hive_flutter/hive_flutter.dart';

import '../models/day_times.dart';

class HiveService {
  HiveService._();
  static final HiveService instance = HiveService._();

  static const String _settingsBox = 'settings';
  static const String _timesBox = 'times';

  Box<dynamic>? _settings;
  Box<dynamic>? _times;

  bool get isReady => _settings != null && _times != null;

  Future<void> init() async {
    await Hive.initFlutter();
    _settings = await Hive.openBox<dynamic>(_settingsBox);
    _times = await Hive.openBox<dynamic>(_timesBox);
  }

  dynamic _read(String key, dynamic fallback) =>
      _settings?.get(key, defaultValue: fallback) ?? fallback;

  Future<void> setSetting(String key, Object value) async {
    await _settings?.put(key, value);
  }

  Future<void> clearAll() async {
    await _settings?.clear();
  }

  double? get latitude {
    final value = _settings?.get('lat');
    return value is num ? value.toDouble() : null;
  }

  double? get longitude {
    final value = _settings?.get('lon');
    return value is num ? value.toDouble() : null;
  }

  Future<void> saveLocation(double lat, double lon) async {
    await _settings?.putAll(<String, dynamic>{'lat': lat, 'lon': lon});
  }

  String? get city => _settings?.get('city') as String?;

  Future<void> saveCity(String value) async {
    await _settings?.put('city', value);
  }

  bool get use12Hour => _read('use12Hour', true) as bool;
  bool get showHijri => _read('showHijri', true) as bool;
  bool get arabicNumbers => _read('arabicNumbers', false) as bool;
  bool get showNawafil => _read('showNawafil', true) as bool;
  int get calculationMethod => _read('calcMethod', 5) as int;

  int get tasbihDhikr => _read('tasbihDhikr', 0) as int;
  int get tasbihCount => _read('tasbihCount', 0) as int;
  int get tasbihTarget => _read('tasbihTarget', 33) as int;
  int get tasbihStreak => _read('tasbihStreak', 0) as int;
  String? get tasbihLastDay => _settings?.get('tasbihLastDay') as String?;

  Future<void> saveStreak(int days, String day) async {
    await _settings?.putAll(<String, dynamic>{
      'tasbihStreak': days,
      'tasbihLastDay': day,
    });
  }

  Future<void> saveTasbih({
    required int dhikr,
    required int count,
    required int target,
  }) async {
    await _settings?.putAll(<String, dynamic>{
      'tasbihDhikr': dhikr,
      'tasbihCount': count,
      'tasbihTarget': target,
    });
  }

  String get language => (_settings?.get('lang') as String?) ?? 'ar';

  Future<void> setLanguage(String value) async {
    await _settings?.put('lang', value);
  }

  String? get userEmail => _settings?.get('userEmail') as String?;
  String? get userName => _settings?.get('userName') as String?;

  Future<void> saveUser(String email, String name) async {
    await _settings?.putAll(<String, dynamic>{
      'userEmail': email,
      'userName': name,
    });
  }

  Future<void> clearUser() async {
    await _settings?.delete('userEmail');
    await _settings?.delete('userName');
  }

  DayTimes? dayTimes(String key) {
    final raw = _times?.get(key);
    if (raw is! Map) return null;
    final map = <String, String>{};
    raw.forEach((k, v) => map[k.toString()] = v.toString());
    final times = DayTimes.fromMap(map);
    return times.isValid ? times : null;
  }

  Future<void> saveDayTimes(String key, DayTimes times) async {
    await _times?.put(key, times.toMap());
  }

  Future<void> clearDayTimes() async {
    await _times?.clear();
  }
}
