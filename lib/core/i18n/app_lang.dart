import 'package:material_ui/material_ui.dart';

import '../services/hive_service.dart';

class AppLang {
  AppLang._();

  static final ValueNotifier<String> notifier = ValueNotifier<String>('ar');

  static String get code => notifier.value;
  static bool get isEn => code == 'en';

  static Future<void> load() async {
    notifier.value = HiveService.instance.language;
  }

  static Future<void> set(String value) async {
    await HiveService.instance.setLanguage(value);
    notifier.value = value;
  }

  static String t(String ar, String en) => isEn ? en : ar;
}
