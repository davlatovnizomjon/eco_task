import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives the manager profile tab: reloads the account on pull-to-refresh and signs out.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  /// Session to clear on sign-out.
  final SessionRepository session;

  /// Wires the handlers of the profile tab.
  ProfileBloc({required this.session}) : super(const ProfileState()) {
    on<ProfileRefreshed>(_onRefreshed);
    on<ProfileSignedOut>(_onSignedOut);
  }

  /// Reloads the signed-in account; a failure is surfaced and the shown account stays.
  Future<void> _onRefreshed(ProfileRefreshed event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(refreshing: true));
    try {
      await session.refreshAccount();
      emit(state.copyWith(refreshing: false));
    } catch (e) {
      emit(state.copyWith(refreshing: false, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()));
    }
  }

  /// Ends the session; the router then moves to the sign-in screen by itself.
  Future<void> _onSignedOut(ProfileSignedOut event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(signingOut: true));
    await session.clearSession();
  }
}
