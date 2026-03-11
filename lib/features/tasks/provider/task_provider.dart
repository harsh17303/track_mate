import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/events/app_event_bus.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../shared/models/task_model.dart';
import '../../points/domain/points_service.dart';
import '../../points/provider/points_provider.dart';
import '../data/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository();
});

final taskProvider = StateNotifierProvider<TaskNotifier, List<TaskModel>>((
  ref,
) {
  final repository = ref.watch(taskRepositoryProvider);
  final pointsService = ref.watch(pointsServiceProvider);
  return TaskNotifier(repository, pointsService);
});

/// Filtered tasks for a specific card
final tasksByCardProvider = Provider.family<List<TaskModel>, String>((
  ref,
  cardId,
) {
  final tasks = ref.watch(taskProvider);
  return tasks.where((t) => t.cardId == cardId).toList();
});

class TaskNotifier extends StateNotifier<List<TaskModel>> {
  final TaskRepository _repository;
  final PointsService _pointsService;

  TaskNotifier(this._repository, this._pointsService) : super([]) {
    loadTasks();
  }

  void loadTasks() {
    state = _repository.getAllTasks();
  }

  Future<TaskModel> addTask({
    required String cardId,
    required String title,
    int weight = 5,
    DateTime? dueTime,
    bool autoReset = true,
  }) async {
    final task = await _repository.addTask(
      cardId: cardId,
      title: title,
      weight: weight,
      dueTime: dueTime,
      autoReset: autoReset,
    );

    // Schedule a notification if the task has a due time
    await NotificationService.scheduleTaskReminder(task);

    loadTasks();
    return task;
  }

  Future<void> completeTask(String taskId) async {
    final task = _repository.getTaskById(taskId);
    if (task == null || task.status == TaskStatus.completed) return;

    task.status = TaskStatus.completed;
    task.completedAt = DateTime.now();
    await _repository.updateTask(task);

    await _pointsService.recordTaskPoints(task);

    // Cancel the reminder once task is done
    await NotificationService.cancelReminder(taskId);

    AppEventBus.fire(TaskCompletedEvent(taskId: taskId, cardId: task.cardId));

    loadTasks();
  }

  Future<void> skipTask(String taskId) async {
    final task = _repository.getTaskById(taskId);
    if (task == null || task.status == TaskStatus.skipped) return;

    task.status = TaskStatus.skipped;
    await _repository.updateTask(task);

    await _pointsService.recordTaskPoints(task);

    AppEventBus.fire(TaskSkippedEvent(taskId: taskId, cardId: task.cardId));

    loadTasks();
  }

  Future<void> undoTask(String taskId) async {
    final task = _repository.getTaskById(taskId);
    if (task == null) return;

    task.status = TaskStatus.pending;
    task.completedAt = null;
    await _repository.updateTask(task);

    // Re-schedule reminder if task has a due time
    await NotificationService.scheduleTaskReminder(task);

    loadTasks();
  }

  Future<void> deleteTask(String taskId) async {
    await NotificationService.cancelReminder(taskId);
    await _repository.deleteTask(taskId);
    loadTasks();
  }

  Future<void> resetDailyTasks() async {
    await _repository.resetDailyTasks();
    // Re-schedule reminders for all pending tasks
    for (final task in _repository.getAllTasks()) {
      if (task.status == TaskStatus.pending) {
        await NotificationService.scheduleTaskReminder(task);
      }
    }
    loadTasks();
  }
}
