import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_lang.dart';
import '../../core/theme/app_colors.dart';
import '../auth/auth_service.dart';
import 'about_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends StatelessWidget {
  final VoidCallback onLoggedOut;

  const MoreScreen({super.key, required this.onLoggedOut});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
             Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Text(
                AppLang.t('المزيد', 'More'),
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _tile(
                    context,
                    icon: Icons.settings_outlined,
                    title: AppLang.t('الإعدادات', 'Settings'),
                    page: const SettingsScreen(),
                  ),
                  _tile(
                    context,
                    icon: Icons.info_outline,
                    title: AppLang.t('عن التطبيق', 'About'),
                    page: const AboutScreen(),
                  ),
                  _accountTile(context),
                  _langTile(context),
                  _logoutTile(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountTile(BuildContext context) {
    final name = AuthService.instance.name ?? '';
    final email = AuthService.instance.email ?? '';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.person_outline,
            color: AppColors.accent,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  name.isEmpty ? AppLang.t('حسابي', 'My account') : name,
                  textAlign: AppLang.isEn ? TextAlign.left : TextAlign.right,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                if (email.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      email,
                      textAlign: AppLang.isEn ? TextAlign.left : TextAlign.right,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _langTile(BuildContext context) {
    final isEn = AppLang.isEn;
    return GestureDetector(
      onTap: () => AppLang.set(isEn ? 'ar' : 'en'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.translate,
              color: AppColors.accent,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLang.t('اللغة', 'Language'),
                textAlign: AppLang.isEn ? TextAlign.left : TextAlign.right,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              isEn ? 'English' : 'العربية',
              style: const TextStyle(
                color: AppColors.accentText,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _logoutTile(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: AppColors.card,
            title:  Text(
              AppLang.t('تسجيل الخروج', 'Sign out'),
              style: const TextStyle(color: Colors.white, fontSize: 17),
            ),
            content:  Text(
              AppLang.t(
                'هتخرج من الحساب وهترجع لشاشة الدخول.',
                'You will be signed out and returned to the login screen.',
              ),
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child:  Text(
                  AppLang.t('إلغاء', 'Cancel'),
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child:  Text(
                  AppLang.t('خروج', 'Sign out'),
                  style: TextStyle(color: AppColors.accentText),
                ),
              ),
            ],
          ),
        );
        if (confirmed != true) return;
        await AuthService.instance.logout();
        onLoggedOut();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.logout, color: AppColors.accent, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLang.t('تسجيل الخروج', 'Sign out'),
                textAlign: AppLang.isEn ? TextAlign.left : TextAlign.right,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget page,
  }) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => page),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.accent, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                textAlign: AppLang.isEn ? TextAlign.left : TextAlign.right,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
            Icon(
              AppLang.isEn ? Icons.chevron_right : Icons.chevron_left,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
