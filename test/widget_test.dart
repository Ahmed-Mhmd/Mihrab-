import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mihrab/core/config/supabase_config.dart';
import 'package:mihrab/core/i18n/app_lang.dart';
import 'package:mihrab/main.dart';

void main() {
  test('AppLang defaults to Arabic', () {
    expect(AppLang.code, 'ar');
    expect(AppLang.t('محراب', 'Mihrab'), 'محراب');
  });

  test('Supabase is configured', () {
    expect(SupabaseConfig.isConfigured, isTrue);
  });

  test('MihrabApp is a widget', () {
    expect(const MihrabApp(), isA<StatefulWidget>());
  });
}
