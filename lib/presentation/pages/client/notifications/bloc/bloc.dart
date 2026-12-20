import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/app_update_repository.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/domain/common/enums/notification_kind.dart';
import 'package:eco_task/infrastructure/dto/models/notification_model.dart';

part 'event.dart';
part 'state.dart';

/// Drives the inbox: a filtered, server-paged list served cache-first, plus the
/// mark-as-read actions, which update the rows in place.
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  /// Data source of the inbox; owned by the app root.
  final NotificationsRepository repository;

  /// Knows where the app can be updated from; owned by the app root.
  final AppUpdateRepository updates;

  /// Wires the handlers of the inbox.
  NotificationsBloc({required this.repository, required this.updates}) : super(const NotificationsState()) {
    on<NotificationsStoreRequested>((event, emit) async {
      try {
        final url = (await updates.check()).storeUrl;
        // No published link: say that something went wrong instead of doing nothing.
        if (url.isEmpty) return emit(state.copyWith(response: const UnExpectedErrorResponse()));
        emit(state.copyWith(storeUrl: url));
      } catch (e) {
        emit(state.copyWith(response: e is ScreenResponse ? e : const UnExpectedErrorResponse()));
      }
    });
    on<NotificationsStarted>((event, emit) => _fetch(emit, refreshing: false));
    on<NotificationsRefreshed>((event, emit) => _fetch(emit, refreshing: true));
    on<NotificationsGroupChanged>((event, emit) {
      emit(state.copyWith(group: event.group, items: const []));
      return _fetch(emit, refreshing: false);
    });
    on<NotificationsMoreRequested>(_onMore);
    on<NotificationsMarkedRead>(_onMarkedRead);
  }

  /// Loads page 1 of the selected group. A non-empty cache is emitted first,
  /// then replaced by the fresh page; a response for a group that is no longer
  /// selected is dropped.
  Future<void> _fetch(Emitter<NotificationsState> emit, {required bool refreshing}) async {
    final group = state.group;
    final cached = repository.cachedInbox(group.name);
    emit(
      state.copyWith(
        items: cached.page.items,
        page: cached.page.page,
        lastPage: cached.page.lastPage,
        refreshing: refreshing,
        status: cached.page.items.isEmpty ? ScreenStatus.loading : ScreenStatus.success,
      ),
    );
    try {
      final fresh = await repository.getInbox(group.name);
      if (state.group != group) return;
      emit(
        state.copyWith(
          items: fresh.page.items,
          page: fresh.page.page,
          lastPage: fresh.page.lastPage,
          status: ScreenStatus.success,
          refreshing: false,
        ),
      );
    } catch (e) {
      if (state.group != group) return;
      final failed = e is ScreenResponse ? e : const UnExpectedErrorResponse();
      final fatal = state.items.isEmpty;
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

  /// Appends the next page; ignored while a fetch runs or on the last page.
  Future<void> _onMore(NotificationsMoreRequested event, Emitter<NotificationsState> emit) async {
    if (state.isLoadingMore || state.status.isLoading || state.page >= state.lastPage) return;
    final group = state.group;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final next = await repository.getInbox(group.name, page: state.page + 1);
      if (state.group != group) return;
      emit(
        state.copyWith(
          items: [...state.items, ...next.page.items],
          page: next.page.page,
          lastPage: next.page.lastPage,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoadingMore: false, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()));
    }
  }

  /// Marks one entry (or all) as read: the request runs in the background and, once the server confirms it, only the
  /// rows already on screen are updated — nothing is reloaded, so no loading is ever shown.
  Future<void> _onMarkedRead(NotificationsMarkedRead event, Emitter<NotificationsState> emit) async {
    /// True for the rows this request is about and that are still unread.
    bool concerns(NotificationModel n) => !n.isRead && (event.id == null || n.id == event.id);
    // An entry that is already read needs no request.
    if (!state.items.any(concerns)) return;
    try {
      await repository.markRead(id: event.id);
      emit(state.copyWith(items: [for (final n in state.items) concerns(n) ? n.asRead() : n]));
    } catch (e) {
      emit(state.copyWith(response: e is ScreenResponse ? e : const UnExpectedErrorResponse()));
      return;
    }
    // The badge of the menu follows; a failure here changes nothing on this page.
    try {
      await repository.refreshUnread();
    } catch (_) {
      // It is counted again on the next load.
    }
  }
}
