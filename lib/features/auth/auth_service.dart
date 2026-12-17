import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../../core/i18n/app_lang.dart';
import '../../core/services/hive_service.dart';

class AuthResult {
  final bool ok;
  final String? error;

  const AuthResult({required this.ok, this.error});
}

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  HiveService get _hive => HiveService.instance;
  SupabaseClient get _client => Supabase.instance.client;

  bool get usesSupabase => SupabaseConfig.isConfigured;

  String? get email {
    if (usesSupabase) return _client.auth.currentUser?.email;
    return _hive.userEmail;
  }

  String? get name {
    if (usesSupabase) {
      final meta = _client.auth.currentUser?.userMetadata;
      final value = meta == null ? null : meta['name'];
      return value is String ? value : null;
    }
    return _hive.userName;
  }

  bool get isLoggedIn {
    if (usesSupabase) return _client.auth.currentSession != null;
    return (email ?? '').isNotEmpty;
  }

  static bool validEmail(String value) {
    final at = value.indexOf('@');
    final dot = value.lastIndexOf('.');
    return at > 0 && dot > at + 1 && dot < value.length - 1;
  }

  Future<AuthResult> login(String email, String password) async {
    final mail = email.trim();
    if (usesSupabase) {
      try {
        await _client.auth
            .signInWithPassword(email: mail, password: password)
            .timeout(const Duration(seconds: 15));
        return const AuthResult(ok: true);
      } on AuthException catch (error) {
        return AuthResult(ok: false, error: _arabic(error.message));
      } catch (_) {
        return AuthResult(
          ok: false,
          error: AppLang.t(
            'مش قادر أوصل للسيرفر. اتأكد من النت وجرب تاني.',
            'Cannot reach the server. Check your connection and try again.',
          ),
        );
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final saved = _hive.userEmail;
    if (saved == null || saved.isEmpty) {
      return AuthResult(
        ok: false,
        error: AppLang.t(
          'مفيش حساب على الجهاز ده. اعمل حساب جديد الأول.',
          'No account on this device. Create one first.',
        ),
      );
    }
    if (saved.toLowerCase() != mail.toLowerCase() || password.length < 6) {
      return AuthResult(
        ok: false,
        error: AppLang.t('الإيميل أو كلمة السر غلط.', 'Wrong email or password.'),
      );
    }
    return const AuthResult(ok: true);
  }

  Future<AuthResult> register(
    String email,
    String password,
    String name,
  ) async {
    final mail = email.trim();
    final displayName = name.trim();
    if (usesSupabase) {
      try {
        final response = await _client.auth
            .signUp(
              email: mail,
              password: password,
              data: <String, dynamic>{'name': displayName},
            )
            .timeout(const Duration(seconds: 15));
        if (response.session == null) {
          return AuthResult(
            ok: false,
            error: AppLang.t(
              'بعتنا إيميل تأكيد على $mail. افتحه واضغط التأكيد وبعدين سجّل دخول.',
              'We sent a confirmation email to $mail. Open it, confirm, then sign in.',
            ),
          );
        }
        return const AuthResult(ok: true);
      } on AuthException catch (error) {
        return AuthResult(ok: false, error: _arabic(error.message));
      } catch (_) {
        return AuthResult(
          ok: false,
          error: AppLang.t(
            'مش قادر أوصل للسيرفر. اتأكد من النت وجرب تاني.',
            'Cannot reach the server. Check your connection and try again.',
          ),
        );
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final saved = _hive.userEmail;
    if (saved != null && saved.isNotEmpty) {
      return AuthResult(
        ok: false,
        error: AppLang.t(
          'في حساب متسجل بالفعل على الجهاز ده.',
          'An account already exists on this device.',
        ),
      );
    }
    await _hive.saveUser(mail, displayName);
    return const AuthResult(ok: true);
  }

  Future<void> logout() async {
    if (usesSupabase) {
      try {
        await _client.auth.signOut();
      } catch (_) {
        return;
      }
      return;
    }
    await _hive.clearUser();
  }

  String _arabic(String message) {
    final text = message.toLowerCase();
    if (text.contains('invalid login credentials')) {
      return AppLang.t('الإيميل أو كلمة السر غلط.', 'Wrong email or password.');
    }
    if (text.contains('already registered') ||
        text.contains('already been registered')) {
      return AppLang.t(
        'الإيميل ده متسجل قبل كده. سجّل دخول بدل ما تعمل حساب جديد.',
        'This email is already registered. Sign in instead.',
      );
    }
    if (text.contains('password')) {
      return AppLang.t(
        'كلمة السر ضعيفة، خليها 6 حروف على الأقل.',
        'Password is too weak. Use at least 6 characters.',
      );
    }
    if (text.contains('email')) {
      return AppLang.t('الإيميل مش صحيح.', 'Invalid email.');
    }
    if (text.contains('network') || text.contains('socket')) {
      return AppLang.t(
        'مش قادر أوصل للسيرفر. اتأكد من النت.',
        'Cannot reach the server. Check your connection.',
      );
    }
    return AppLang.t('حصلت مشكلة: $message', 'Something went wrong: $message');
  }
}
