part of 'bloc.dart';

/// Base of every action the "About us" screen can dispatch.
sealed class AboutEvent {
  /// Allows the events to have const constructors.
  const AboutEvent();
}

/// The screen opened or the user asked to retry — load the page.
final class AboutStarted extends AboutEvent {
  /// Fires the load.
  const AboutStarted();
}
