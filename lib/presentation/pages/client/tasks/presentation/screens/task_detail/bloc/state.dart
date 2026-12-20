part of 'bloc.dart';

/// Sentinel that lets `copyWith` tell "leave this field alone" apart from "set it to null".
const _absent = Object();

/// Everything the order details screen renders itself from.
class TaskDetailState extends Equatable {
  /// Request lifecycle of the load.
  final ScreenStatus status;

  /// One-shot feedback for the listener to present; reset by the next emit.
  final ScreenResponse? response;

  /// Why the last load failed (kept until the next failure); the error state describes it. Null before any failure.
  final ScreenResponse? failure;

  /// The loaded order (cached or fresh); null until the first answer.
  final TaskModel? task;

  /// True while a refresh is in flight; pull-to-refresh awaits it.
  final bool refreshing;

  /// True while the cancel request is being sent.
  final bool busy;

  /// One-shot: the cancel went through, so the cancel sheet should close.
  final bool finished;

  /// Builds the initial state.
  const TaskDetailState({
    this.status = ScreenStatus.initial,
    this.response,
    this.failure,
    this.task,
    this.refreshing = false,
    this.busy = false,
    this.finished = false,
  });

  /// Copies the state; [response] and [finished] reset unless passed, so each fires once per emit.
  TaskDetailState copyWith({
    ScreenStatus? status,
    Object? response = _absent,
    ScreenResponse? failure,
    TaskModel? task,
    bool? refreshing,
    bool? busy,
    bool finished = false,
  }) => TaskDetailState(
    status: status ?? this.status,
    response: identical(response, _absent) ? null : response as ScreenResponse?,
    failure: failure ?? this.failure,
    task: task ?? this.task,
    refreshing: refreshing ?? this.refreshing,
    busy: busy ?? this.busy,
    finished: finished,
  );

  @override
  List<Object?> get props => [status, response, failure, task, refreshing, busy, finished];
}
