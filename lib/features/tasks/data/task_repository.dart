import 'package:uuid/uuid.dart';
import '../../../core/database/hive_service.dart';
import '../../../shared/models/task_model.dart';

class TaskRepository {
  final _uuid = const Uuid();

  List<TaskModel> getAllTasks() {
    return HiveService.tasks.values.toList();
  }

  List<TaskModel> getTasksByCardId(String cardId) {
    return HiveService.tasks.values.where((t) => t.cardId == cardId).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  TaskModel? getTaskById(String id) {
    return HiveService.tasks.values.cast<TaskModel?>().firstWhere(
      (t) => t?.id == id,
      orElse: () => null,
    );
  }

  Future<TaskModel> addTask({
    required String cardId,
    required String title,
    int weight = 5,
    DateTime? dueTime,
    bool autoReset = true,
  }) async {
    final task = TaskModel(
      id: _uuid.v4(),
      cardId: cardId,
      title: title,
      weight: weight,
      dueTime: dueTime,
      autoReset: autoReset,
    );
    await HiveService.tasks.put(task.id, task);
    return task;
  }

  Future<void> updateTask(TaskModel task) async {
    await HiveService.tasks.put(task.id, task);
  }

  Future<void> deleteTask(String id) async {
    await HiveService.tasks.delete(id);
  }

  Future<void> deleteTasksByCardId(String cardId) async {
    final keys = HiveService.tasks.values
        .where((t) => t.cardId == cardId)
        .map((t) => t.id)
        .toList();
    await HiveService.tasks.deleteAll(keys);
  }

  /// Resets all auto-reset tasks to pending — called at day rollover
  Future<void> resetDailyTasks() async {
    for (final task in HiveService.tasks.values.where((t) => t.autoReset)) {
      task.status = TaskStatus.pending;
      task.completedAt = null;
      await task.save();
    }
  }

  /// Resets tasks that belong to a specific card
  Future<void> resetTasksForCard(String cardId) async {
    for (final task in HiveService.tasks.values.where(
      (t) => t.cardId == cardId && t.autoReset,
    )) {
      task.status = TaskStatus.pending;
      task.completedAt = null;
      await task.save();
    }
  }
}
