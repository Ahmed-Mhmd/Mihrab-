class DayTimes {
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;

  const DayTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  factory DayTimes.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final timings = data['timings'] as Map<String, dynamic>;
    String pick(String key) => (timings[key] as String).split(' ').first;
    return DayTimes(
      fajr: pick('Fajr'),
      sunrise: pick('Sunrise'),
      dhuhr: pick('Dhuhr'),
      asr: pick('Asr'),
      maghrib: pick('Maghrib'),
      isha: pick('Isha'),
    );
  }

  factory DayTimes.fromMap(Map<String, String> map) => DayTimes(
        fajr: map['fajr'] ?? '',
        sunrise: map['sunrise'] ?? '',
        dhuhr: map['dhuhr'] ?? '',
        asr: map['asr'] ?? '',
        maghrib: map['maghrib'] ?? '',
        isha: map['isha'] ?? '',
      );

  Map<String, String> toMap() => <String, String>{
        'fajr': fajr,
        'sunrise': sunrise,
        'dhuhr': dhuhr,
        'asr': asr,
        'maghrib': maghrib,
        'isha': isha,
      };

  bool get isValid =>
      fajr.isNotEmpty &&
      sunrise.isNotEmpty &&
      dhuhr.isNotEmpty &&
      asr.isNotEmpty &&
      maghrib.isNotEmpty &&
      isha.isNotEmpty;
}
