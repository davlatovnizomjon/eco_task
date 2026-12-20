part of 'bloc.dart';

/// Base of every action the task details screen can dispatch.
sealed class TaskDetailEvent {
  /// Allows the events to have const constructors.
  const TaskDetailEvent();
}

/// The screen opened — load the task.
final class TaskDetailStarted extends TaskDetailEvent {
  /// Fires the first load.
  const TaskDetailStarted();
}

/// Pull-to-refresh — reload the task.
final class TaskDetailRefreshed extends TaskDetailEvent {
  /// Reloads while keeping the current task visible.
  const TaskDetailRefreshed();
}

/// The boss confirmed a client's new order.
final class TaskDetailApproved extends TaskDetailEvent {
  /// Confirms the order; the screen closes afterwards.
  const TaskDetailApproved();
}

/// The boss declined a client's new order.
final class TaskDetailRejected extends TaskDetailEvent {
  /// Cancels the order; the screen closes afterwards.
  const TaskDetailRejected();
}

/// The delete confirmation was accepted.
final class TaskDetailDeleted extends TaskDetailEvent {
  /// Deletes the task; the screen closes afterwards.
  const TaskDetailDeleted();
}
