part of 'bloc.dart';

/// Base of every action the session-expired logout can dispatch.
sealed class SessionExpiredEvent {
  /// Allows the events to have const constructors.
  const SessionExpiredEvent();
}

/// "Qayta kirish" was pressed — end the session for good.
final class SessionEnded extends SessionExpiredEvent {
  /// Starts the cleanup.
  const SessionEnded();
}
