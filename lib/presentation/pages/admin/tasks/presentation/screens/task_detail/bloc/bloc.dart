import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/infrastructure/repository/tasks_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives one task's details screen: loads the task (cache first) and cancels it with the admin's reason.
class TaskDetailBloc extends Bloc<TaskDetailEvent, TaskDetailState> {
  /// Data source of every task request; owned by the app root.
  final TasksRepository repository;

  /// Id of the task this screen shows.
  final String taskId;

  /// Wires the handlers of the details screen.
  TaskDetailBloc({required this.repository, required this.taskId}) : super(const TaskDetailState()) {
    on<TaskDetailStarted>((event, emit) => _load(emit, refreshing: false));
    on<TaskDetailRefreshed>((event, emit) => _load(emit, refreshing: true));
    on<TaskDetailCanceled>(_onCanceled);
    on<TaskDetailApproved>(_onApproved);
  }

  /// Emits the cached task first (if any), then the fresh one. An error keeps a cached task on screen and only
  /// surfaces the failure.
  Future<void> _load(Emitter<TaskDetailState> emit, {required bool refreshing}) async {
    final cached = repository.cachedTask(taskId);
    emit(
      state.copyWith(
        task: cached,
        refreshing: refreshing,
        status: cached == null ? ScreenStatus.loading : ScreenStatus.success,
      ),
    );
    try {
      emit(state.copyWith(task: await repository.getTask(taskId), status: ScreenStatus.success, refreshing: false));
    } catch (e) {
      final failed = e is ScreenResponse ? e : const UnExpectedErrorResponse();
      final fatal = state.task == null;
      emit(
        state.copyWith(
          status: fatal ? ScreenStatus.error : ScreenStatus.success,
          refreshing: false,
          failure: failed,
          response: fatal && !isNoInternet(failed) ? null : failed,
        ),
      );
    }
  }

  /// Cancels the task with the reason, replaces it with the answer and tells the sheet to close; a failure goes to
  /// `response` and leaves the sheet open.
  Future<void> _onCanceled(TaskDetailCanceled event, Emitter<TaskDetailState> emit) async {
    emit(state.copyWith(busy: true));
    try {
      emit(
        state.copyWith(
          task: await repository.cancelTask(taskId, reason: event.reason.trim()),
          busy: false,
          finished: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(busy: false, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()));
    }
  }

  /// Approves the submitted result and shows the completed task.
  Future<void> _onApproved(TaskDetailApproved event, Emitter<TaskDetailState> emit) async {
    emit(state.copyWith(busy: true));
    try {
      emit(state.copyWith(task: await repository.confirm(taskId), busy: false));
    } catch (e) {
      emit(state.copyWith(busy: false, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()));
    }
  }
}
