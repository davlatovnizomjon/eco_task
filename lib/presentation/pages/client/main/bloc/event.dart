part of 'bloc.dart';

/// Base of every action the role shell can dispatch.
sealed class MainEvent {
  /// Allows the events to have const constructors.
  const MainEvent();
}

/// The home page opened — reload the signed-in account (the profile).
final class MainStarted extends MainEvent {
  /// Fires the profile reload.
  const MainStarted();
}
