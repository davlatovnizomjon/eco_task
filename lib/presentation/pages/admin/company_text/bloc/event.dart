part of 'bloc.dart';

/// Base of every action of the text editor.
sealed class CompanyTextEvent {
  /// Allows the events to have const constructors.
  const CompanyTextEvent();
}

/// The editor opened.
final class CompanyTextStarted extends CompanyTextEvent {
  /// Builds the event.
  const CompanyTextStarted();
}

/// A field changed; only the given ones are replaced.
final class CompanyTextEdited extends CompanyTextEvent {
  /// New headline, or null to keep it.
  final String? title;

  /// New text, or null to keep it.
  final String? message;

  /// New Instagram link, or null to keep it.
  final String? instagram;

  /// Builds the event.
  const CompanyTextEdited({this.title, this.message, this.instagram});
}

/// "Saqlash" was pressed.
final class CompanyTextSaved extends CompanyTextEvent {
  /// Builds the event.
  const CompanyTextSaved();
}
