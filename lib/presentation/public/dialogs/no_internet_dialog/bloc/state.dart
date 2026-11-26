part of 'bloc.dart';

/// Everything the no-internet dialog renders itself from.
class NoInternetState extends Equatable {
  /// True while the connection check runs (the button spins and ignores taps).
  final bool checking;

  /// One-shot: the server answered, so the dialog should close and the screen should reload.
  final bool online;

  /// True once a check found the server still unreachable (the dialog says so).
  final bool stillOffline;

  /// Builds the initial state.
  const NoInternetState({this.checking = false, this.online = false, this.stillOffline = false});

  @override
  List<Object?> get props => [checking, online, stillOffline];
}
