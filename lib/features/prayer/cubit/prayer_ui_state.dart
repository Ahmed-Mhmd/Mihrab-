import '../../../core/services/prayer_service.dart';

enum PrayerStatus { loading, ready, error }

class PrayerUiState {
  final PrayerStatus status;
  final String? error;
  final bool refreshing;
  final DateTime now;
  final List<PrayerSlot> slots;
  final PrayerSlot? next;
  final PrayerSlot? previous;
  final Duration remaining;
  final String city;

  const PrayerUiState({
    required this.status,
    required this.now,
    required this.slots,
    required this.remaining,
    required this.city,
    this.error,
    this.refreshing = false,
    this.next,
    this.previous,
  });

  factory PrayerUiState.initial() => PrayerUiState(
        status: PrayerStatus.loading,
        now: DateTime.now(),
        slots: const <PrayerSlot>[],
        remaining: Duration.zero,
        city: '',
      );

  PrayerUiState copyWith({
    PrayerStatus? status,
    String? error,
    bool clearError = false,
    bool? refreshing,
    DateTime? now,
    List<PrayerSlot>? slots,
    PrayerSlot? next,
    PrayerSlot? previous,
    Duration? remaining,
    String? city,
  }) {
    return PrayerUiState(
      status: status ?? this.status,
      error: clearError ? null : (error ?? this.error),
      refreshing: refreshing ?? this.refreshing,
      now: now ?? this.now,
      slots: slots ?? this.slots,
      next: next ?? this.next,
      previous: previous ?? this.previous,
      remaining: remaining ?? this.remaining,
      city: city ?? this.city,
    );
  }
}
