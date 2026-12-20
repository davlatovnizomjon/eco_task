part of 'bloc.dart';

/// Base of every action of the download sheet.
sealed class ExportEvent {
  /// Allows the events to have const constructors.
  const ExportEvent();
}

/// A row of the sheet was tapped.
final class ExportRequested extends ExportEvent {
  /// `staff`, `clients`, `finance`, `tasks` or `all`.
  final String kind;

  /// Builds the event.
  const ExportRequested(this.kind);
}
