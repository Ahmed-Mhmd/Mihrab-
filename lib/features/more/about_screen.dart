import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'عن التطبيق',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 18),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Center(
            child: Image.asset(
              'assets/icons/mosque_192.png',
              width: 72,
              height: 72,
              color: AppColors.accent,
              colorBlendMode: BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: 14),
          const Center(
            child: Text(
              'محراب',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              'الإصدار 1.0.0',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'تطبيق مواقيت الصلاة والقبلة والأذكار، بيحسب المواقيت على موقعك '
            'ويشتغل من غير إنترنت بعد أول مرة.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 26),
          _row('المواقيت', 'Aladhan API + تخزين محلي على الجهاز'),
          _row('القبلة', 'بوصلة الجهاز + حساب اتجاه الكعبة'),
          _row('الأذكار', '128 باب و316 ذكر'),
          _row('التخزين', 'Hive'),
          _row('إدارة الحالة', 'Cubit'),
        ],
      ),
    );
  }

  Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
