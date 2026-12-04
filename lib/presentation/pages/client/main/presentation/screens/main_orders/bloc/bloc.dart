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

/// Drives the home page order list: the client's orders with status new, in progress, in review (newest first), server-paged and served cache-first,
/// with pull-to-refresh and load-more; it reloads itself whenever an order is written.
class MainOrdersBloc extends Bloc<MainOrdersEvent, MainOrdersState> {
  /// Data source of every order request; owned by the app root.
  final TasksRepository repository;

  /// Which orders this list shows.
  static const _query = TaskQuery(
    statuses: {TaskStatus.fresh, TaskStatus.prog, TaskStatus.rev},
    sort: TaskSort.created,
  );

  /// Wires the handlers of the list.
  MainOrdersBloc({required this.repository}) : super(const MainOrdersState()) {
    on<MainOrdersStarted>((event, emit) => _fetch(emit, refreshing: false));
    on<MainOrdersRefreshed>((event, emit) => _fetch(emit, refreshing: true));
    on<MainOrdersMoreRequested>(_onMore);
    on<MainOrdersChanged>(_onChanged);
    repository.changes.addListener(_changed);
  }

  /// Asks for a quiet reload after any write to the orders, wherever it was made.
  void _changed() => add(const MainOrdersChanged());

  @override
  Future<void> close() {
    repository.changes.removeListener(_changed);
    return super.close();
  }

  /// Swaps in a fresh first page while the cards stay on screen, so a canceled order simply leaves the list. A failure
  /// keeps what is shown.
  Future<void> _onChanged(MainOrdersChanged event, Emitter<MainOrdersState> emit) async {
    try {
      final fresh = await repository.getTasks(_query);
      emit(
        state.copyWith(status: ScreenStatus.success, items: fresh.items, page: fresh.page, lastPage: fresh.lastPage),
      );
    } catch (_) {}
  }

  /// Loads page 1. A non-empty cache is emitted first as `success`, then replaced by the fresh page; an error keeps a
  /// non-empty cache on screen and, with nothing to show, turns into the error state.
  Future<void> _fetch(Emitter<MainOrdersState> emit, {required bool refreshing}) async {
    final cached = repository.cachedTasks(_query);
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
      final fresh = await repository.getTasks(_query);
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
  Future<void> _onMore(MainOrdersMoreRequested event, Emitter<MainOrdersState> emit) async {
    if (state.isLoadingMore || state.status.isLoading || state.page >= state.lastPage) return;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final next = await repository.getTasks(_query, page: state.page + 1);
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
