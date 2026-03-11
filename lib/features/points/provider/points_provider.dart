import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../data/points_repository.dart';
import '../domain/points_service.dart';

final pointsRepositoryProvider = Provider<PointsRepository>((ref) {
  return PointsRepository();
});

final pointsServiceProvider = Provider<PointsService>((ref) {
  final repository = ref.watch(pointsRepositoryProvider);
  return PointsService(repository);
});

class PointsState {
  final int dailyScore;
  final int weeklyScore;
  final int lifetimeScore;

  const PointsState({
    this.dailyScore = 0,
    this.weeklyScore = 0,
    this.lifetimeScore = 0,
  });

  PointsState copyWith({int? daily, int? weekly, int? lifetime}) {
    return PointsState(
      dailyScore: daily ?? dailyScore,
      weeklyScore: weekly ?? weeklyScore,
      lifetimeScore: lifetime ?? lifetimeScore,
    );
  }
}

final pointsProvider = StateNotifierProvider<PointsNotifier, PointsState>((
  ref,
) {
  final service = ref.watch(pointsServiceProvider);
  return PointsNotifier(service);
});

class PointsNotifier extends StateNotifier<PointsState> {
  final PointsService _service;

  PointsNotifier(this._service) : super(const PointsState()) {
    refresh();
  }

  void refresh() {
    state = PointsState(
      dailyScore: _service.getTodayScore(),
      weeklyScore: _service.getThisWeekScore(),
      lifetimeScore: _service.getLifetimeScore(),
    );
  }
}
