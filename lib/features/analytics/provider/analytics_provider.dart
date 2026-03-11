import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../domain/streak_service.dart';

final streakServiceProvider = Provider<StreakService>((ref) => StreakService());

class AnalyticsState {
  final int currentStreak;
  final int longestStreak;
  final Map<DateTime, int> heatmapData;
  final List<DailyCompletion> weeklyCompletions;

  const AnalyticsState({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.heatmapData = const {},
    this.weeklyCompletions = const [],
  });
}

final analyticsProvider =
    StateNotifierProvider<AnalyticsNotifier, AnalyticsState>((ref) {
      final service = ref.watch(streakServiceProvider);
      return AnalyticsNotifier(service);
    });

class AnalyticsNotifier extends StateNotifier<AnalyticsState> {
  final StreakService _service;

  AnalyticsNotifier(this._service) : super(const AnalyticsState()) {
    refresh();
  }

  void refresh() {
    state = AnalyticsState(
      currentStreak: _service.getCurrentStreak(),
      longestStreak: _service.getLongestStreak(),
      heatmapData: _service.getCompletionHeatmapData(),
      weeklyCompletions: _service.getDailyCompletions(days: 7),
    );
  }
}
