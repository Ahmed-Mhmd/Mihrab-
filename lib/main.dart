import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/i18n/app_lang.dart';
import 'core/services/hive_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_service.dart';
import 'features/auth/login_screen.dart';
import 'features/prayer/cubit/prayer_cubit.dart';
import 'features/prayer/prayer_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.instance.init();
  await AppLang.load();
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  }
  runApp(const MihrabApp());
}

class MihrabApp extends StatefulWidget {
  const MihrabApp({super.key});

  @override
  State<MihrabApp> createState() => _MihrabAppState();
}

class _MihrabAppState extends State<MihrabApp> {
  late bool _loggedIn = AuthService.instance.isLoggedIn;

  void _refresh() {
    setState(() => _loggedIn = AuthService.instance.isLoggedIn);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PrayerCubit>(
      create: (_) => PrayerCubit(),
      child: ValueListenableBuilder<String>(
        valueListenable: AppLang.notifier,
        builder: (context, code, _) {
          final direction = code == 'en' ? TextDirection.ltr : TextDirection.rtl;
          return MaterialApp(
            key: ValueKey<bool>(_loggedIn),
            title: 'Mihrab',
            builder: (context, child) =>
                Directionality(textDirection: direction, child: child!),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.dark,
            home: _loggedIn
                ? PrayerScreen(onLoggedOut: _refresh)
                : LoginScreen(onLoggedIn: _refresh),
          );
        },
      ),
    );
  }
}
