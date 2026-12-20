import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/infrastructure/repository/session_repository.dart';

part 'event.dart';
part 'state.dart';

/// Ends an expired session for the error state's "Qayta kirish" button: the tokens, the stored account and every cached
/// answer are dropped through [SessionRepository.clearSession] — without a request to the backend, whose token is already
/// dead — and then the state reports `ended` so the screen can open sign-in.
class SessionExpiredBloc extends Bloc<SessionExpiredEvent, SessionExpiredState> {
  /// Owner of the session and the cache cleanup; owned by the app root.
  final SessionRepository session;

  /// How long the button spins before the session is cleared and sign-in opens.
  static const minEnding = Duration(seconds: 2);

  /// Wires the handler.
  SessionExpiredBloc({required this.session}) : super(const SessionExpiredState()) {
    on<SessionEnded>(_onEnded);
  }

  /// Clears the session once; taps while it runs are ignored.
  Future<void> _onEnded(SessionEnded event, Emitter<SessionExpiredState> emit) async {
    if (state.ending) return;
    emit(const SessionExpiredState(ending: true));
    // The spinner stays for [minEnding] before the session goes: clearing is instant, and the screen would otherwise
    // leave before the user saw the button react.
    await Future<void>.delayed(minEnding);
    await session.clearSession(revokeRemotely: false);
    emit(const SessionExpiredState(ended: true));
  }
}
