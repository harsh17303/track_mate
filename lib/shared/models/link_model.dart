import 'package:hive/hive.dart';

part 'link_model.g.dart';

@HiveType(typeId: 4)
enum LinkType {
  @HiveField(0)
  taskToTask,
  @HiveField(1)
  cardToCard,
}

@HiveType(typeId: 5)
class LinkModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String sourceId;

  @HiveField(2)
  late String targetId;

  @HiveField(3)
  late LinkType type;

  @HiveField(4)
  late bool isEnabled;

  @HiveField(5)
  late DateTime createdAt;

  LinkModel({
    required this.id,
    required this.sourceId,
    required this.targetId,
    this.type = LinkType.taskToTask,
    this.isEnabled = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
