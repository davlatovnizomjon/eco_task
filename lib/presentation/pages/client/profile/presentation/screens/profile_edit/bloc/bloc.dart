import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

part 'event.dart';
part 'state.dart';

/// Drives the profile edit form: keeps the typed name and phone and saves them to the signed-in account.
class ProfileEditBloc extends Bloc<ProfileEditEvent, ProfileEditState> {
  /// Owner of the signed-in account; owned by the app root.
  final SessionRepository session;

  /// Starts from the current name and phone of the account.
  ProfileEditBloc({required this.session})
    : super(
        ProfileEditState(
          name: session.user.value!.user.name,
          phone: PhoneFormatter.display(session.user.value!.user.phone),
        ),
      ) {
    on<ProfileEditNameChanged>((event, emit) => emit(state.copyWith(name: event.value)));
    on<ProfileEditPhoneChanged>((event, emit) => emit(state.copyWith(phone: event.value)));
    on<ProfileEditSubmitted>(_onSubmitted);
  }

  /// Saves the name and phone; an invalid form is reported without a request.
  Future<void> _onSubmitted(ProfileEditSubmitted event, Emitter<ProfileEditState> emit) async {
    final invalid = state.nameError ?? state.phoneError;
    if (invalid != null) {
      emit(state.copyWith(showErrors: true, response: MessageErrorResponse(invalid)));
      return;
    }
    emit(state.copyWith(status: ScreenStatus.loading, showErrors: true));
    try {
      await session.updateAccount(name: state.name.trim(), phone: PhoneFormatter.apiValue(state.phone));
      emit(state.copyWith(status: ScreenStatus.success, saved: true));
    } catch (e) {
      emit(
        state.copyWith(
          status: ScreenStatus.initial,
          response: e is ScreenResponse ? e : const UnExpectedErrorResponse(),
        ),
      );
    }
  }
}
