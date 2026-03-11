import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 2)
enum TaskStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  completed,
  @HiveField(2)
  skipped,
}

@HiveType(typeId: 3)
class TaskModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String cardId;

  @HiveField(2)
  late String title;

  @HiveField(3)
  late int weight;

  @HiveField(4)
  DateTime? dueTime;

  @HiveField(5)
  late TaskStatus status;

  @HiveField(6)
  late bool autoReset;

  @HiveField(7)
  late DateTime createdAt;

  @HiveField(8)
  DateTime? completedAt;

  TaskModel({
    required this.id,
    required this.cardId,
    required this.title,
    this.weight = 5,
    this.dueTime,
    this.status = TaskStatus.pending,
    this.autoReset = true,
    DateTime? createdAt,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
