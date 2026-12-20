part of 'bloc.dart';

/// Sentinel that lets `copyWith` tell "leave this field alone" apart from "set it to null".
const _absent = Object();

/// Everything the home page order list renders itself from.
class MainOrdersState extends Equatable {
  /// Request lifecycle of the first page.
  final ScreenStatus status;

  /// One-shot feedback for the listener to present; reset by the next emit.
  final ScreenResponse? response;

  /// Why the last load failed (kept until the next failure); the error state describes it. Null before any failure.
  final ScreenResponse? failure;

  /// Loaded orders (cached or fresh), pages appended in order.
  final List<TaskModel> items;

  /// Number of the last loaded page.
  final int page;

  /// Number of the last page the server has.
  final int lastPage;

  /// True while the next page is loading; shows the bottom spinner.
  final bool isLoadingMore;

  /// True while a refresh is in flight. Pull-to-refresh awaits THIS rather than `status`, which flips to success on the
  /// cached emit.
  final bool refreshing;

  /// Builds the initial, empty state.
  const MainOrdersState({
    this.status = ScreenStatus.initial,
    this.response,
    this.failure,
    this.items = const [],
    this.page = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.refreshing = false,
  });

  /// Copies the state, resetting [response] unless a new one is passed so the same message can fire again.
  MainOrdersState copyWith({
    ScreenStatus? status,
    Object? response = _absent,
    ScreenResponse? failure,
    List<TaskModel>? items,
    int? page,
    int? lastPage,
    bool? isLoadingMore,
    bool? refreshing,
  }) => MainOrdersState(
    status: status ?? this.status,
    response: identical(response, _absent) ? null : response as ScreenResponse?,
    failure: failure ?? this.failure,
    items: items ?? this.items,
    page: page ?? this.page,
    lastPage: lastPage ?? this.lastPage,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    refreshing: refreshing ?? this.refreshing,
  );

  @override
  List<Object?> get props => [status, response, failure, items, page, lastPage, isLoadingMore, refreshing];
}
