part of 'bloc.dart';

/// Base of every action of the search screen.
sealed class ChatSearchEvent {
  /// Allows the events to have const constructors.
  const ChatSearchEvent();
}

/// The typed text changed (or retry was pressed).
final class ChatSearchChanged extends ChatSearchEvent {
  /// Text to look for.
  final String text;

  /// Carries the text.
  const ChatSearchChanged(this.text);
}
