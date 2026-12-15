import 'package:material_ui/material_ui.dart';

import '../../core/services/hive_service.dart';
import '../../core/theme/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final HiveService _hive = HiveService.instance;

  static const Map<int, String> _methods = <int, String>{
    5: 'الهيئة المصرية العامة للمساحة',
    4: 'أم القرى - مكة المكرمة',
    3: 'رابطة العالم الإسلامي',
    2: 'الجمعية الإسلامية لأمريكا الشمالية',
    1: 'جامعة العلوم الإسلامية - كراتشي',
  };

  Future<void> _set(String key, Object value) async {
    await _hive.setSetting(key, value);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الإعدادات'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 26),
        children: [
          _switchRow('نظام 12 ساعة', _hive.use12Hour, 'use12Hour'),
          _switchRow('التاريخ الهجري', _hive.showHijri, 'showHijri'),
          _section('ضبط التاريخ الهجري'),
          _switchRow('ارقام عربية', _hive.arabicNumbers, 'arabicNumbers'),
          _switchRow('عرض مواقيت النوافل', _hive.showNawafil, 'showNawafil'),
          _section('ضبط حساب المواقيت'),
          _methodRow(),
          const SizedBox(height: 18),
          _resetRow(),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          title,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _switchRow(String title, bool value, String key) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: (v) => _set(key, v),
          ),
        ],
      ),
    );
  }

  Widget _methodRow() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'طريقة الحساب',
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
          const SizedBox(width: 8),
          DropdownButton<int>(
            value: _hive.calculationMethod,
            underline: const SizedBox.shrink(),
            dropdownColor: AppColors.card,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            iconEnabledColor: AppColors.textMuted,
            items: [
              for (final entry in _methods.entries)
                DropdownMenuItem<int>(
                  value: entry.key,
                  child: Text(entry.value),
                ),
            ],
            onChanged: (v) {
              if (v != null) _set('calcMethod', v);
            },
          ),
        ],
      ),
    );
  }

  Widget _resetRow() {
    return GestureDetector(
      onTap: () async {
        await _hive.clearAll();
        if (mounted) setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'مسح كل الإعدادات',
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.accent, fontSize: 15),
              ),
            ),
            const Icon(
              Icons.delete_outline,
              color: AppColors.accent,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
