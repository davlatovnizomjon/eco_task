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

/// Sends the assigned team to work: the open task becomes "in progress".
final class TaskDetailStartedWork extends TaskDetailEvent {
  /// Builds the event.
  const TaskDetailStartedWork();
}

/// Closes the running task as done.
final class TaskDetailCompleted extends TaskDetailEvent {
  /// Builds the event.
  const TaskDetailCompleted();
}

/// Closes the running task as not done, for the given [reason].
final class TaskDetailFailed extends TaskDetailEvent {
  /// Why the work was not done; required.
  final String reason;

  /// Builds the event.
  const TaskDetailFailed(this.reason);
}
