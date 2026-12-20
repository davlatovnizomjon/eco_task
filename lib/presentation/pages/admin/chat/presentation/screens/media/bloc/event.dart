part of 'bloc.dart';

/// Base of every action of the media screen.
sealed class ChatMediaEvent {
  /// Allows the events to have const constructors.
  const ChatMediaEvent();
}

/// The screen opened or retry was pressed.
final class ChatMediaStarted extends ChatMediaEvent {
  /// Fires the load.
  const ChatMediaStarted();
}

/// A tab was chosen.
final class ChatMediaTabChanged extends ChatMediaEvent {
  /// True for the files tab.
  final bool files;

  /// Carries the tab.
  const ChatMediaTabChanged(this.files);
}
