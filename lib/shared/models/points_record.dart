import 'package:hive/hive.dart';

part 'points_record.g.dart';

@HiveType(typeId: 6)
class PointsRecord extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String taskId;

  @HiveField(2)
  late int points;

  @HiveField(3)
  late DateTime recordedAt;

  PointsRecord({
    required this.id,
    required this.taskId,
    required this.points,
    DateTime? recordedAt,
  }) : recordedAt = recordedAt ?? DateTime.now();
}
