import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_lang.dart';
import '../../core/theme/app_colors.dart';
import 'auth_service.dart';
import 'auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback onRegistered;

  const RegisterScreen({super.key, required this.onRegistered});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await AuthService.instance.register(
      _email.text,
      _password.text,
      _name.text,
    );
    if (!mounted) return;
    if (result.ok) {
      if (mounted) setState(() => _loading = false);
      widget.onRegistered();
      return;
    }
    setState(() {
      _loading = false;
      _error = result.error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 26, 28, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeader(
                  title: AppLang.t('إنشاء حساب', 'Create account'),
                  subtitle: AppLang.t(
                    'اعمل حسابك في أقل من دقيقة',
                    'Takes less than a minute',
                  ),
                ),
                const SizedBox(height: 26),
                AuthField(
                  hint: AppLang.t('الاسم', 'Name'),
                  controller: _name,
                  validator: (value) {
                    if (value == null || value.trim().length < 3) {
                      return AppLang.t('اكتب اسمك', 'Enter your name');
                    }
                    return null;
                  },
                ),
                AuthField(
                  hint: AppLang.t('الإيميل', 'Email'),
                  controller: _email,
                  keyboard: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return AppLang.t('اكتب الإيميل', 'Enter your email');
                    }
                    if (!AuthService.validEmail(value.trim())) {
                      return AppLang.t('الإيميل مش صحيح', 'Invalid email');
                    }
                    return null;
                  },
                ),
                AuthField(
                  hint: AppLang.t('كلمة السر', 'Password'),
                  controller: _password,
                  obscure: true,
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return AppLang.t(
                        'كلمة السر 6 حروف على الأقل',
                        'At least 6 characters',
                      );
                    }
                    return null;
                  },
                ),
                AuthField(
                  hint: AppLang.t('تأكيد كلمة السر', 'Confirm password'),
                  controller: _confirm,
                  obscure: true,
                  validator: (value) {
                    if (value != _password.text) {
                      return AppLang.t(
                        'كلمتين السر مش زي بعض',
                        'Passwords do not match',
                      );
                    }
                    return null;
                  },
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      _error!,
                      textAlign: AppLang.isEn
                          ? TextAlign.left
                          : TextAlign.right,
                      style: const TextStyle(
                        color: AppColors.accentText,
                        fontSize: 12,
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                AuthButton(
                  label: AppLang.t('إنشاء الحساب', 'Create account'),
                  loading: _loading,
                  onTap: _submit,
                ),
                const SizedBox(height: 20),
                AuthFooter(
                  question: AppLang.t(
                    'عندك حساب بالفعل؟ ',
                    'Already have an account? ',
                  ),
                  action: AppLang.t('سجل دخول', 'Sign in'),
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
