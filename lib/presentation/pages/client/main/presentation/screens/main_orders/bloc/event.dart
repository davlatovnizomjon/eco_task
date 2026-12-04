part of 'bloc.dart';

/// Base of every action the home page order list can dispatch.
sealed class MainOrdersEvent {
  /// Allows the events to have const constructors.
  const MainOrdersEvent();
}

/// The screen opened — load the first page.
final class MainOrdersStarted extends MainOrdersEvent {
  /// Fires the first load.
  const MainOrdersStarted();
}

/// Pull-to-refresh — reload page 1.
final class MainOrdersRefreshed extends MainOrdersEvent {
  /// Reloads while keeping the current items visible.
  const MainOrdersRefreshed();
}

/// An order was created, edited or canceled somewhere in the app.
final class MainOrdersChanged extends MainOrdersEvent {
  /// Reloads page 1 quietly: no skeleton and no spinner.
  const MainOrdersChanged();
}

/// The user scrolled near the end of the list.
final class MainOrdersMoreRequested extends MainOrdersEvent {
  /// Loads the next page, if there is one.
  const MainOrdersMoreRequested();
}
