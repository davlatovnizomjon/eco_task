import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/task_sort.dart';
import 'package:eco_task/domain/common/enums/task_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/infrastructure/dto/models/task_query.dart';
import 'package:eco_task/infrastructure/repository/tasks_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives one tab of the order history: its closed orders (newest first), server-paged and served cache-first, with
/// pull-to-refresh and load-more.
class ArchiveBloc extends Bloc<ArchiveEvent, ArchiveState> {
  /// Data source of every order request; owned by the app root.
  final TasksRepository repository;

  /// Which orders each tab shows: all closed ones, the finished ones, the ones that did not happen (canceled or failed).
  static const _queries = [
    TaskQuery(statuses: {TaskStatus.done, TaskStatus.fail, TaskStatus.canc}, sort: TaskSort.created),
    TaskQuery(statuses: {TaskStatus.done}, sort: TaskSort.created),
    TaskQuery(statuses: {TaskStatus.fail, TaskStatus.canc}, sort: TaskSort.created),
  ];

  /// Which tab this list is: 0 all, 1 finished, 2 canceled. Every tab has its own bloc.
  final int tab;

  /// Wires the handlers of the list.
  ArchiveBloc({required this.repository, required this.tab}) : super(const ArchiveState()) {
    on<ArchiveStarted>((event, emit) => _fetch(emit, refreshing: false));
    on<ArchiveRefreshed>((event, emit) => _fetch(emit, refreshing: true));
    on<ArchiveMoreRequested>(_onMore);
  }

  /// Loads page 1. A non-empty cache is emitted first as `success`, then replaced by the fresh page; an error keeps a
  /// non-empty cache on screen and, with nothing to show, turns into the error state.
  Future<void> _fetch(Emitter<ArchiveState> emit, {required bool refreshing}) async {
    final query = _queries[tab];
    final cached = repository.cachedTasks(query);
    emit(
      state.copyWith(
        refreshing: refreshing,
        // The cached cards stay on screen (also while pulling to refresh) until the fresh page replaces them; only without
        // a cache does the skeleton show.
        status: cached.items.isEmpty ? ScreenStatus.loading : ScreenStatus.success,
        items: cached.items,
        page: cached.page,
        lastPage: cached.lastPage,
      ),
    );
    try {
      final fresh = await repository.getTasks(query);
      emit(
        state.copyWith(
          status: ScreenStatus.success,
          items: fresh.items,
          page: fresh.page,
          lastPage: fresh.lastPage,
          refreshing: false,
        ),
      );
    } catch (e) {
      final failed = e is ScreenResponse ? e : const UnExpectedErrorResponse();
      final fatal = state.items.isEmpty;
      emit(
        state.copyWith(
          status: fatal ? ScreenStatus.error : ScreenStatus.success,
          refreshing: false,
          failure: failed,
          // Nothing to show: the screen draws the error state itself, so no dialog on top of it — except "no internet",
          // which has its own dialog instead of an error state.
          response: fatal && !isNoInternet(failed) ? null : failed,
        ),
      );
    }
  }

  /// Appends the next page; ignored while a fetch runs or on the last page.
  Future<void> _onMore(ArchiveMoreRequested event, Emitter<ArchiveState> emit) async {
    if (state.isLoadingMore || state.status.isLoading || state.page >= state.lastPage) return;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final next = await repository.getTasks(_queries[tab], page: state.page + 1);
      emit(
        state.copyWith(
          items: [...state.items, ...next.items],
          page: next.page,
          lastPage: next.lastPage,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoadingMore: false, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()));
    }
  }
}
