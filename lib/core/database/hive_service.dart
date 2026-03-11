import 'package:hive_flutter/hive_flutter.dart';
import '../../shared/models/card_model.dart';
import '../../shared/models/task_model.dart';
import '../../shared/models/link_model.dart';
import '../../shared/models/points_record.dart';

class HiveService {
  static const String cardsBox = 'cards';
  static const String tasksBox = 'tasks';
  static const String linksBox = 'links';
  static const String pointsBox = 'points';

  static Future<void> initHive() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(LifecycleTypeAdapter());
    Hive.registerAdapter(CardModelAdapter());
    Hive.registerAdapter(TaskStatusAdapter());
    Hive.registerAdapter(TaskModelAdapter());
    Hive.registerAdapter(LinkTypeAdapter());
    Hive.registerAdapter(LinkModelAdapter());
    Hive.registerAdapter(PointsRecordAdapter());

    // Open boxes
    await Hive.openBox<CardModel>(cardsBox);
    await Hive.openBox<TaskModel>(tasksBox);
    await Hive.openBox<LinkModel>(linksBox);
    await Hive.openBox<PointsRecord>(pointsBox);
  }

  static Box<CardModel> get cards => Hive.box<CardModel>(cardsBox);
  static Box<TaskModel> get tasks => Hive.box<TaskModel>(tasksBox);
  static Box<LinkModel> get links => Hive.box<LinkModel>(linksBox);
  static Box<PointsRecord> get points => Hive.box<PointsRecord>(pointsBox);
}
