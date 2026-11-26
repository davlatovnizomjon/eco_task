part of 'bloc.dart';

/// Base of every action the archive of closed orders can dispatch.
sealed class ArchiveEvent {
  /// Allows the events to have const constructors.
  const ArchiveEvent();
}

/// The screen opened — load the first page.
final class ArchiveStarted extends ArchiveEvent {
  /// Fires the first load.
  const ArchiveStarted();
}

/// Pull-to-refresh — reload page 1.
final class ArchiveRefreshed extends ArchiveEvent {
  /// Reloads while keeping the current items visible.
  const ArchiveRefreshed();
}

/// The user scrolled near the end of the list.
final class ArchiveMoreRequested extends ArchiveEvent {
  /// Loads the next page, if there is one.
  const ArchiveMoreRequested();
}
