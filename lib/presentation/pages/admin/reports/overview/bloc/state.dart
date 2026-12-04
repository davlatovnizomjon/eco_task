part of 'bloc.dart';

/// What the report tab shows.
class OverviewState extends Equatable {
  /// Numbers of the chosen currency and year; null until the first answer (the shimmer shows).
  final ReportOverview? overview;

  /// Currency shown: `USD` or `UZS`.
  final String currency;

  /// Year of the monthly chart.
  final int year;

  /// Loading state of the latest request.
  final ScreenStatus status;

  /// A failure to show once, then cleared.
  final ScreenResponse? response;

  /// Builds a state; a new tab starts in dollars.
  const OverviewState({
    this.overview,
    this.currency = 'USD',
    required this.year,
    this.status = ScreenStatus.initial,
    this.response,
  });

  /// Copy with the given fields replaced; [response] is cleared unless given again.
  OverviewState copyWith({
    ReportOverview? overview,
    bool clearOverview = false,
    String? currency,
    int? year,
    ScreenStatus? status,
    ScreenResponse? response,
  }) => OverviewState(
    overview: clearOverview ? null : overview ?? this.overview,
    currency: currency ?? this.currency,
    year: year ?? this.year,
    status: status ?? this.status,
    response: response,
  );

  @override
  List<Object?> get props => [overview, currency, year, status, response];
}
