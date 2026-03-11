import 'package:uuid/uuid.dart';
import '../../../core/database/hive_service.dart';
import '../../../shared/models/points_record.dart';

class PointsRepository {
  final _uuid = const Uuid();

  Future<PointsRecord> addRecord({
    required String taskId,
    required int points,
  }) async {
    final record = PointsRecord(id: _uuid.v4(), taskId: taskId, points: points);
    await HiveService.points.put(record.id, record);
    return record;
  }

  int getDailyScore(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return HiveService.points.values
        .where((r) => r.recordedAt.isAfter(start) && r.recordedAt.isBefore(end))
        .fold(0, (sum, r) => sum + r.points);
  }

  int getWeeklyScore(DateTime weekStart) {
    final start = DateTime(weekStart.year, weekStart.month, weekStart.day);
    final end = start.add(const Duration(days: 7));
    return HiveService.points.values
        .where((r) => r.recordedAt.isAfter(start) && r.recordedAt.isBefore(end))
        .fold(0, (sum, r) => sum + r.points);
  }

  int getLifetimeScore() {
    return HiveService.points.values.fold(0, (sum, r) => sum + r.points);
  }

  List<PointsRecord> getRecordsForRange(DateTime start, DateTime end) {
    return HiveService.points.values
        .where((r) => r.recordedAt.isAfter(start) && r.recordedAt.isBefore(end))
        .toList()
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
  }
}
