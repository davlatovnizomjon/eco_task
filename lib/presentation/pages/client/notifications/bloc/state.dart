part of 'bloc.dart';

/// Sentinel that lets `copyWith` tell "leave this field alone" apart from
/// "set it to null".
const _absent = Object();

/// Everything the inbox renders itself from.
class NotificationsState extends Equatable {
  /// Request lifecycle of the first page.
  final ScreenStatus status;

  /// One-shot feedback for the listener to present; reset by the next emit.
  final ScreenResponse? response;

  /// Why the last load failed (kept until the next failure); the error state describes it. Null before any failure.
  final ScreenResponse? failure;

  /// Selected filter tab.
  final NotificationGroup group;

  /// Loaded rows (cached or fresh), pages appended in order.
  final List<NotificationModel> items;

  /// Number of the last loaded page.
  final int page;

  /// Number of the last page the server has.
  final int lastPage;

  /// True while the next page is loading; shows the bottom spinner.
  final bool isLoadingMore;

  /// True while a refresh is in flight; pull-to-refresh awaits it.
  final bool refreshing;

  /// One-shot: the store page to open now; reset by the next emit.
  final String? storeUrl;

  /// Builds the initial state on the "all" tab.
  const NotificationsState({
    this.storeUrl,
    this.status = ScreenStatus.initial,
    this.response,
    this.failure,
    this.group = NotificationGroup.all,
    this.items = const [],
    this.page = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.refreshing = false,
  });

  /// Copies the state, resetting [response] unless a new one is passed so the
  /// same message can fire again on a later emit.
  NotificationsState copyWith({
    String? storeUrl,
    ScreenStatus? status,
    Object? response = _absent,
    ScreenResponse? failure,
    NotificationGroup? group,
    List<NotificationModel>? items,
    int? page,
    int? lastPage,
    bool? isLoadingMore,
    bool? refreshing,
  }) => NotificationsState(
    storeUrl: storeUrl,
    status: status ?? this.status,
    response: identical(response, _absent) ? null : response as ScreenResponse?,
    failure: failure ?? this.failure,
    group: group ?? this.group,
    items: items ?? this.items,
    page: page ?? this.page,
    lastPage: lastPage ?? this.lastPage,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    refreshing: refreshing ?? this.refreshing,
  );

  @override
  List<Object?> get props => [
    storeUrl,
    status,
    response,
    failure,
    group,
    items,
    page,
    lastPage,
    isLoadingMore,
    refreshing,
  ];
}
