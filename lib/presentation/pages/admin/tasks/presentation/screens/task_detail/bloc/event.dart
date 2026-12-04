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

/// The client sent the cancel form.
final class TaskDetailCanceled extends TaskDetailEvent {
  /// Why the task is canceled; the dispatcher reads it. Must not be blank.
  final String reason;

  /// Carries the reason.
  const TaskDetailCanceled(this.reason);
}

/// The admin approved a submitted result.
final class TaskDetailApproved extends TaskDetailEvent {
  /// Completes the task.
  const TaskDetailApproved();
}
