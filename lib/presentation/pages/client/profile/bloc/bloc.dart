import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives the client menu data: signs the client out.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  /// Session to clear on sign-out.
  final SessionRepository session;

  /// Wires the handler of the menu.
  ProfileBloc({required this.session}) : super(const ProfileState()) {
    on<ProfileSignedOut>(_onSignedOut);
  }

  /// Ends the session; the router then moves to the sign-in screen by itself.
  Future<void> _onSignedOut(ProfileSignedOut event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(signingOut: true));
    await session.clearSession();
  }
}
