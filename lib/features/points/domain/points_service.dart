import '../../../shared/models/task_model.dart';
import '../data/points_repository.dart';

class PointsService {
  final PointsRepository _repository;

  PointsService(this._repository);

  /// Returns points to award based on task status
  int calculatePoints(TaskModel task) {
    switch (task.status) {
      case TaskStatus.completed:
        return task.weight;
      case TaskStatus.skipped:
        return -(task.weight ~/ 2).clamp(0, 5);
      case TaskStatus.pending:
        return 0;
    }
  }

  /// Record points earned from a task action
  Future<int> recordTaskPoints(TaskModel task) async {
    final points = calculatePoints(task);
    if (points != 0) {
      await _repository.addRecord(taskId: task.id, points: points);
    }
    return points;
  }

  int getTodayScore() {
    return _repository.getDailyScore(DateTime.now());
  }

  int getThisWeekScore() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    return _repository.getWeeklyScore(weekStart);
  }

  int getLifetimeScore() {
    return _repository.getLifetimeScore();
  }
}
