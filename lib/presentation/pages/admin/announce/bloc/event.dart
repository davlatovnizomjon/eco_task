part of 'bloc.dart';

/// Base of every action of the announcement form.
sealed class AnnounceEvent {
  /// Allows the events to have const constructors.
  const AnnounceEvent();
}

/// A "Kimga" option was picked.
final class AnnounceAudienceChanged extends AnnounceEvent {
  /// `all`, `workers`, `managers` or `clients`.
  final String value;

  /// Builds the event.
  const AnnounceAudienceChanged(this.value);
}

/// The title field changed.
final class AnnounceTitleChanged extends AnnounceEvent {
  /// Field text.
  final String value;

  /// Builds the event.
  const AnnounceTitleChanged(this.value);
}

/// The text field changed.
final class AnnounceBodyChanged extends AnnounceEvent {
  /// Field text.
  final String value;

  /// Builds the event.
  const AnnounceBodyChanged(this.value);
}

/// "Yuborish" was pressed.
final class AnnounceSent extends AnnounceEvent {
  /// Builds the event.
  const AnnounceSent();
}
