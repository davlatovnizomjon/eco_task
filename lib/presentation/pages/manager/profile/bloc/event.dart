part of 'bloc.dart';

/// Base of every action the profile tab can dispatch.
sealed class ProfileEvent {
  /// Allows the events to have const constructors.
  const ProfileEvent();
}

/// Pull-to-refresh — reload the signed-in account.
final class ProfileRefreshed extends ProfileEvent {
  /// Reloads the account while keeping the current one visible.
  const ProfileRefreshed();
}

/// The user confirmed signing out.
final class ProfileSignedOut extends ProfileEvent {
  /// Clears the session; the router then returns to the sign-in screen.
  const ProfileSignedOut();
}
