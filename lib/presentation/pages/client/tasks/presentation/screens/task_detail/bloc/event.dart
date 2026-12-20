part of 'bloc.dart';

/// Base of every action the order details screen can dispatch.
sealed class TaskDetailEvent {
  /// Allows the events to have const constructors.
  const TaskDetailEvent();
}

/// The screen opened — load the order.
final class TaskDetailStarted extends TaskDetailEvent {
  /// Fires the first load.
  const TaskDetailStarted();
}

/// Reload the order, e.g. after it was edited.
final class TaskDetailRefreshed extends TaskDetailEvent {
  /// Reloads while keeping the current order visible.
  const TaskDetailRefreshed();
}

/// The client sent the cancel form.
final class TaskDetailCanceled extends TaskDetailEvent {
  /// Why the order is canceled; the dispatcher reads it. Must not be blank.
  final String reason;

  /// Carries the reason.
  const TaskDetailCanceled(this.reason);
}
