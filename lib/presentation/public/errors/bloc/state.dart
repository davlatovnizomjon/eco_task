part of 'bloc.dart';

/// Everything the "Qayta kirish" button renders itself from.
class SessionExpiredState extends Equatable {
  /// True while the session is being cleared (the button ignores further taps).
  final bool ending;

  /// One-shot: the session is gone, so the screen should open sign-in.
  final bool ended;

  /// Builds the initial state.
  const SessionExpiredState({this.ending = false, this.ended = false});

  @override
  List<Object?> get props => [ending, ended];
}
