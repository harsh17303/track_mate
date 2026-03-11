import '../../../core/database/hive_service.dart';
import '../../../shared/models/task_model.dart';

class StreakService {
  /// Returns the current daily completion streak (consecutive days with ≥1 completed task)
  int getCurrentStreak() {
    final allTasks = HiveService.tasks.values.toList();
    if (allTasks.isEmpty) return 0;

    // Build a set of dates with at least one completed task
    final completedDates = <String>{};
    for (final task in allTasks) {
      if (task.status == TaskStatus.completed && task.completedAt != null) {
        completedDates.add(_dateKey(task.completedAt!));
      }
    }

    if (completedDates.isEmpty) return 0;

    int streak = 0;
    var checking = DateTime.now();

    while (true) {
      final key = _dateKey(checking);
      if (completedDates.contains(key)) {
        streak++;
        checking = checking.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }

  /// Returns the longest streak ever recorded
  int getLongestStreak() {
    final allTasks = HiveService.tasks.values.toList();
    if (allTasks.isEmpty) return 0;

    final completedDates = <DateTime>{};
    for (final task in allTasks) {
      if (task.status == TaskStatus.completed && task.completedAt != null) {
        final d = task.completedAt!;
        completedDates.add(DateTime(d.year, d.month, d.day));
      }
    }

    if (completedDates.isEmpty) return 0;

    final sorted = completedDates.toList()..sort();
    int maxStreak = 1;
    int current = 1;

    for (int i = 1; i < sorted.length; i++) {
      final diff = sorted[i].difference(sorted[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > maxStreak) maxStreak = current;
      } else if (diff > 1) {
        current = 1;
      }
    }

    return maxStreak;
  }

  /// Returns a map of date → completed task count for the last [days] days
  Map<DateTime, int> getCompletionHeatmapData({int days = 91}) {
    final result = <DateTime, int>{};
    final cutoff = DateTime.now().subtract(Duration(days: days));

    for (final task in HiveService.tasks.values) {
      if (task.status == TaskStatus.completed && task.completedAt != null) {
        final d = task.completedAt!;
        if (d.isAfter(cutoff)) {
          final key = DateTime(d.year, d.month, d.day);
          result[key] = (result[key] ?? 0) + 1;
        }
      }
    }

    return result;
  }

  /// Returns daily completion counts for the last [days] days (for bar chart)
  List<DailyCompletion> getDailyCompletions({int days = 7}) {
    final now = DateTime.now();
    final result = <DailyCompletion>[];

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = DateTime(date.year, date.month, date.day);
      final keyStr = _dateKey(date);

      int count = 0;
      for (final task in HiveService.tasks.values) {
        if (task.status == TaskStatus.completed && task.completedAt != null) {
          if (_dateKey(task.completedAt!) == keyStr) count++;
        }
      }

      result.add(DailyCompletion(date: key, count: count));
    }

    return result;
  }

  String _dateKey(DateTime dt) => '${dt.year}-${dt.month}-${dt.day}';
}

class DailyCompletion {
  final DateTime date;
  final int count;
  const DailyCompletion({required this.date, required this.count});
}
