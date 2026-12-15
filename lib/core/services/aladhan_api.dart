import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/day_times.dart';

class AladhanApi {
  static const _base = 'https://api.aladhan.com/v1/timings';

  Future<DayTimes> fetchDay({
    required double latitude,
    required double longitude,
    required DateTime date,
    required int method,
  }) async {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final uri = Uri.parse('$_base/$day-$month-${date.year}').replace(
      queryParameters: <String, String>{
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'method': method.toString(),
      },
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('Aladhan: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['code'] != 200) {
      throw Exception('Aladhan: ${body['status']}');
    }

    final times = DayTimes.fromJson(body);
    if (!times.isValid) throw Exception('Aladhan: رد ناقص');
    return times;
  }
}
