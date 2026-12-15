import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/prayer_service.dart';
import 'prayer_ui_state.dart';

class PrayerCubit extends Cubit<PrayerUiState> {
  PrayerCubit() : super(PrayerUiState.initial());

  Timer? _ticker;

  Future<void> load() async {
    emit(state.copyWith(status: PrayerStatus.loading, clearError: true));
    try {
      await PrayerService.instance.init();
      await PrayerService.instance.loadTimes();
    } catch (e) {
      emit(
        state.copyWith(
          status: PrayerStatus.error,
          error: e is LocationFailure
              ? e.message
              : 'حصلت مشكلة في تحديد الموقع، جرب تاني.',
        ),
      );
      return;
    }
    _emitReady();
    _startTicker();
  }

  Future<void> refreshLocation() async {
    if (state.refreshing) return;
    emit(state.copyWith(refreshing: true));
    try {
      await PrayerService.instance.refreshAll();
      await PrayerService.instance.loadTimes();
      emit(state.copyWith(refreshing: false));
      _emitReady();
    } catch (_) {
      emit(state.copyWith(refreshing: false));
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _emitReady());
  }

  void _emitReady() {
    if (isClosed) return;
    final service = PrayerService.instance;
    final now = DateTime.now();
    final slots = service.slotsFor(now);
    if (slots.isEmpty) return;

    final next = service.nextMain(now);
    emit(
      state.copyWith(
        status: PrayerStatus.ready,
        now: now,
        slots: slots,
        next: next,
        previous: service.previousMain(now),
        remaining: next.start.difference(now),
        city: service.city,
      ),
    );
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
