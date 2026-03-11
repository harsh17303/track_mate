import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/events/app_event_bus.dart';
import '../../../shared/models/link_model.dart';
import '../../../shared/models/task_model.dart';
import '../../tasks/data/task_repository.dart';
import '../../points/data/points_repository.dart';
import '../../points/domain/points_service.dart';
import '../data/link_repository.dart';
import 'dart:async';

final linkRepositoryProvider = Provider<LinkRepository>((ref) {
  return LinkRepository();
});

final _taskRepoForLinksProvider = Provider<TaskRepository>(
  (ref) => TaskRepository(),
);
final _pointsRepoForLinksProvider = Provider<PointsRepository>(
  (ref) => PointsRepository(),
);

final linkProvider = StateNotifierProvider<LinkNotifier, List<LinkModel>>((
  ref,
) {
  final linkRepo = ref.watch(linkRepositoryProvider);
  final taskRepo = ref.watch(_taskRepoForLinksProvider);
  final pointsRepo = ref.watch(_pointsRepoForLinksProvider);
  return LinkNotifier(linkRepo, taskRepo, PointsService(pointsRepo));
});

class LinkNotifier extends StateNotifier<List<LinkModel>> {
  final LinkRepository _linkRepo;
  final TaskRepository _taskRepo;
  final PointsService _pointsService;
  StreamSubscription<AppEvent>? _subscription;

  LinkNotifier(this._linkRepo, this._taskRepo, this._pointsService)
    : super([]) {
    loadLinks();
    _listenToEvents();
  }

  void loadLinks() {
    state = _linkRepo.getAllLinks();
  }

  void _listenToEvents() {
    _subscription = AppEventBus.stream.listen((event) {
      if (event is TaskCompletedEvent) {
        _handleTaskCompleted(event.taskId);
      }
    });
  }

  Future<void> _handleTaskCompleted(String sourceTaskId) async {
    final links = _linkRepo.getEnabledLinksBySource(sourceTaskId);
    for (final link in links) {
      if (link.type == LinkType.taskToTask) {
        final targetTask = _taskRepo.getTaskById(link.targetId);
        if (targetTask != null && targetTask.status != TaskStatus.completed) {
          targetTask.status = TaskStatus.completed;
          targetTask.completedAt = DateTime.now();
          await _taskRepo.updateTask(targetTask);
          await _pointsService.recordTaskPoints(targetTask);
          AppEventBus.fire(
            TaskCompletedEvent(
              taskId: targetTask.id,
              cardId: targetTask.cardId,
            ),
          );
        }
      }
    }
  }

  Future<LinkModel> addLink({
    required String sourceId,
    required String targetId,
    LinkType type = LinkType.taskToTask,
  }) async {
    final link = await _linkRepo.addLink(
      sourceId: sourceId,
      targetId: targetId,
      type: type,
    );
    loadLinks();
    return link;
  }

  Future<void> toggleLink(String id) async {
    await _linkRepo.toggleLink(id);
    loadLinks();
  }

  Future<void> deleteLink(String id) async {
    await _linkRepo.deleteLink(id);
    loadLinks();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
