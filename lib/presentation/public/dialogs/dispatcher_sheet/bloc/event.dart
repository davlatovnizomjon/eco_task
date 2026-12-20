part of 'bloc.dart';

/// Base of every action the dispatcher sheet can dispatch.
sealed class DispatcherEvent {
  /// Allows the events to have const constructors.
  const DispatcherEvent();
}

/// The sheet opened or the user pressed "retry" — request the contacts.
final class DispatcherStarted extends DispatcherEvent {
  /// Fires the contacts request.
  const DispatcherStarted();
}
