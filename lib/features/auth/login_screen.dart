import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_lang.dart';
import '../../core/theme/app_colors.dart';
import 'auth_service.dart';
import 'auth_widgets.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoggedIn;

  const LoginScreen({super.key, required this.onLoggedIn});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await AuthService.instance.login(_email.text, _password.text);
    if (!mounted) return;
    if (result.ok) {
      if (mounted) setState(() => _loading = false);
      widget.onLoggedIn();
      return;
    }
    setState(() {
      _loading = false;
      _error = result.error;
    });
  }

  void _openRegister() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RegisterScreen(onRegistered: widget.onLoggedIn),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 36, 28, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeader(
                  title: AppLang.t('محراب', 'Mihrab'),
                  subtitle: AppLang.t(
                    'أهلاً بيك، سجّل دخولك',
                    'Welcome back, sign in',
                  ),
                ),
                const SizedBox(height: 30),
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
                  label: AppLang.t('دخول', 'Sign in'),
                  loading: _loading,
                  onTap: _submit,
                ),
                const SizedBox(height: 22),
                AuthFooter(
                  question: AppLang.t('معندكش حساب؟ ', 'No account? '),
                  action: AppLang.t('اعمل حساب جديد', 'Create one'),
                  onTap: _loading ? () {} : _openRegister,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
