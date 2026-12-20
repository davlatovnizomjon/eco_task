part of 'bloc.dart';

/// Base of every action the no-internet dialog can dispatch.
sealed class NoInternetEvent {
  /// Allows the events to have const constructors.
  const NoInternetEvent();
}

/// "Qayta urinish" was pressed — check whether the server can be reached again.
final class NoInternetRetried extends NoInternetEvent {
  /// Fires the connection check.
  const NoInternetRetried();
}
