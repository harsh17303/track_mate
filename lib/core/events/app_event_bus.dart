import 'dart:async';

abstract class AppEvent {}

class TaskCompletedEvent extends AppEvent {
  final String taskId;
  final String cardId;
  TaskCompletedEvent({required this.taskId, required this.cardId});
}

class TaskSkippedEvent extends AppEvent {
  final String taskId;
  final String cardId;
  TaskSkippedEvent({required this.taskId, required this.cardId});
}

class DailyResetEvent extends AppEvent {}

class AppEventBus {
  static final _controller = StreamController<AppEvent>.broadcast();

  static Stream<AppEvent> get stream => _controller.stream;

  static void fire(AppEvent event) {
    _controller.add(event);
  }

  static void dispose() {
    _controller.close();
  }
}
