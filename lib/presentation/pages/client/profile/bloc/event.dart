part of 'bloc.dart';

/// Base of every action the client menu data can dispatch.
sealed class ProfileEvent {
  /// Allows the events to have const constructors.
  const ProfileEvent();
}

/// The user confirmed signing out.
final class ProfileSignedOut extends ProfileEvent {
  /// Clears the session; the router then returns to the sign-in screen.
  const ProfileSignedOut();
}
