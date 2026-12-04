part of 'bloc.dart';

/// Base of every action the report tab can dispatch.
sealed class OverviewEvent {
  /// Allows the events to have const constructors.
  const OverviewEvent();
}

/// The tab opened.
final class OverviewStarted extends OverviewEvent {
  /// Builds the event.
  const OverviewStarted();
}

/// Pull-to-refresh or a retry.
final class OverviewRefreshed extends OverviewEvent {
  /// Builds the event.
  const OverviewRefreshed();
}

/// The currency chip was tapped: dollars become so‘m and back.
final class OverviewCurrencyToggled extends OverviewEvent {
  /// Builds the event.
  const OverviewCurrencyToggled();
}

/// The year arrows of the monthly chart were tapped.
final class OverviewYearMoved extends OverviewEvent {
  /// −1 for the previous year, +1 for the next.
  final int step;

  /// Builds the event.
  const OverviewYearMoved(this.step);
}
