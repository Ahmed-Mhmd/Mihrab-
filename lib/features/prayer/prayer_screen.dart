import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_lang.dart';
import '../../core/services/hive_service.dart';
import '../../core/services/prayer_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/cta_button.dart';
import '../../core/widgets/date_divider.dart';
import '../../core/widgets/info_note.dart';
import '../../core/widgets/location_pill.dart';
import '../../core/widgets/next_prayer_hero.dart';
import '../../core/widgets/prayer_tile.dart';
import '../adhkar/adhkar_screen.dart';
import '../more/more_screen.dart';
import '../more/settings_screen.dart';
import '../tasbih/tasbih_screen.dart';
import 'cubit/prayer_cubit.dart';
import 'cubit/prayer_ui_state.dart';

class PrayerScreen extends StatefulWidget {
  final VoidCallback onLoggedOut;

  const PrayerScreen({super.key, required this.onLoggedOut});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    context.read<PrayerCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: [
            const _PrayerTab(),
            const AdhkarScreen(),
            const TasbihScreen(),
            MoreScreen(onLoggedOut: widget.onLoggedOut),
          ],
        ),
      ),
      bottomNavigationBar: _nav(),
    );
  }

  Widget _navIcon(String name, int i) {
    return Image.asset(
      'assets/icons/${name}_192.png',
      width: 30,
      height: 30,
      color: _index == i ? AppColors.accent : const Color(0xFF7C8399),
      colorBlendMode: BlendMode.srcIn,
    );
  }

  Widget _nav() {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.background,
        elevation: 0,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: const Color(0xFF7C8399),
        selectedFontSize: 10,
        unselectedFontSize: 10,
        items: [
          BottomNavigationBarItem(
            icon: _navIcon('mosque', 0),
            label: AppLang.t('المواقيت', 'Prayer times'),
          ),
          BottomNavigationBarItem(
            icon: _navIcon('adhkar', 1),
            label: AppLang.t('الأذكار', 'Adhkar'),
          ),
          BottomNavigationBarItem(icon: _navIcon('tasbih', 2), label: AppLang.t('السبحة', 'Tasbih')),
          BottomNavigationBarItem(icon: _navIcon('more', 3), label: AppLang.t('المزيد', 'More')),
        ],
      ),
    );
  }
}

class _PrayerTab extends StatelessWidget {
  const _PrayerTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrayerCubit, PrayerUiState>(
      builder: (context, state) {
        if (state.status == PrayerStatus.error) {
          return _errorView(context, state.error);
        }
        if (state.status == PrayerStatus.loading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          );
        }
        return _content(context, state);
      },
    );
  }

  Widget _content(BuildContext context, PrayerUiState state) {
    final now = state.now;
    final showNawafil = HiveService.instance.showNawafil;
    final slots = showNawafil
        ? state.slots
        : state.slots.where((s) => !s.secondary).toList();
    final nextMain = state.next!;
    final previousMain = state.previous!;

    final nextInToday = slots.any(
      (s) => s.start.isAtSameMomentAs(nextMain.start),
    );

    final total = nextMain.start.difference(previousMain.start).inSeconds;
    final elapsed = now.difference(previousMain.start).inSeconds;
    final progress =
        total <= 0 ? 0.0 : (elapsed / total).clamp(0.0, 1.0).toDouble();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Center(
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: state.refreshing
                ? null
                : () => context.read<PrayerCubit>().refreshLocation(),
            child: Opacity(
              opacity: state.refreshing ? 0.5 : 1,
              child: LocationPill(city: state.city),
            ),
          ),
        ),
        const SizedBox(height: 26),
        NextPrayerHero(
          prayerName: nextMain.name,
          countdown: PrayerService.formatRemaining(state.remaining),
          progress: progress,
          isNight: PrayerService.instance.isNight(now),
        ),
        const SizedBox(height: 26),
        DateDivider(text: PrayerService.instance.hijriLabel(now)),
        const SizedBox(height: 16),
        ...slots.expand(
          (slot) => [
            PrayerTile(
              name: slot.name,
              time: slot.end == null
                  ? PrayerService.formatClock(slot.start)
                  : '${PrayerService.formatClock(slot.start)} - '
                        '${PrayerService.formatClock(slot.end!)}',
              state: _stateFor(slot, now, nextInToday ? nextMain : null),
              approximate: slot.approximate,
            ),
            const SizedBox(height: 15),
          ],
        ),
        const SizedBox(height: 14),
        const InfoNote(),
        const SizedBox(height: 22),
        CtaButton(
          label: 'لدي اختلاف أكثر من دقيقتين',
          onTap: () => _showDiffDialog(context),
        ),
      ],
    );
  }

  void _showDiffDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text(
          'اختلاف أكثر من دقيقتين',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        content: const Text(
          'لو المواقيت مختلفة عن مسجدك بأكتر من دقيقتين، جرّب تغيّر طريقة الحساب من الإعدادات — الهيئة المصرية هي الافتراضية.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.6,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'تمام',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
            child: const Text(
              'افتح الإعدادات',
              style: TextStyle(color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }

  PrayerState _stateFor(
    PrayerSlot slot,
    DateTime now,
    PrayerSlot? nextMain,
  ) {
    if (slot.secondary) return PrayerState.secondary;
    if (nextMain != null && slot.start.isAtSameMomentAs(nextMain.start)) {
      return PrayerState.current;
    }
    if (slot.start.isBefore(now)) return PrayerState.passed;
    return PrayerState.upcoming;
  }

  Widget _errorView(BuildContext context, String? message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message ?? 'حصلت مشكلة، جرب تاني.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => context.read<PrayerCubit>().load(),
              child: const Text('جرّب تاني'),
            ),
          ],
        ),
      ),
    );
  }
}
