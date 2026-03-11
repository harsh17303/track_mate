import 'package:hive/hive.dart';

part 'card_model.g.dart';

@HiveType(typeId: 0)
enum LifecycleType {
  @HiveField(0)
  daily,
  @HiveField(1)
  weekly,
  @HiveField(2)
  monthly,
  @HiveField(3)
  dateRange,
  @HiveField(4)
  oneTime,
}

@HiveType(typeId: 1)
class CardModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late String description;

  @HiveField(3)
  late String category;

  @HiveField(4)
  late String colorHex;

  @HiveField(5)
  late String icon;

  @override
  String toString() {
    return 'CardModel{id: $id, title: $title, description: $description, category: $category, colorHex: $colorHex, icon: $icon, lifecycleType: $lifecycleType, startDate: $startDate, endDate: $endDate, isActive: $isActive, createdAt: $createdAt}';
  }

  @HiveField(6)
  late LifecycleType lifecycleType;

  @HiveField(7)
  DateTime? startDate;

  @HiveField(8)
  DateTime? endDate;

  @HiveField(9)
  late bool isActive;

  @HiveField(10)
  late DateTime createdAt;

  CardModel({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'General',
    this.colorHex = '#7C3AED',
    this.icon = 'star',
    this.lifecycleType = LifecycleType.daily,
    this.startDate,
    this.endDate,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
