import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/media_picker.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/files_repository.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

part 'event.dart';
part 'state.dart';

/// Drives the profile edit form: keeps the typed name and phone and saves them to the signed-in account, and
/// uploads a new photo as soon as it is chosen.
class ProfileEditBloc extends Bloc<ProfileEditEvent, ProfileEditState> {
  /// Owner of the signed-in account; owned by the app root.
  final SessionRepository session;

  /// Uploads of the photo; owned by the app root.
  final FilesRepository files;

  /// Starts from the current name and phone of the account.
  ProfileEditBloc({required this.session, required this.files}) : super(_initial(session)) {
    // Typing in a field takes its error away at once; the next "Saqlash" checks again.
    on<ProfileEditNameChanged>((event, emit) => emit(state.copyWith(name: event.value, showNameError: false)));
    on<ProfileEditPhoneChanged>((event, emit) => emit(state.copyWith(phone: event.value, showPhoneError: false)));
    on<ProfileEditSubmitted>(_onSubmitted);
    on<ProfileEditPhotoPicked>(_onPhotoPicked);
  }

  /// The form filled from the signed-in account, which is also what changes are measured against.
  static ProfileEditState _initial(SessionRepository session) {
    final me = session.user.value!.user;
    final name = me.hasName ? me.name : '';
    final phone = PhoneFormatter.national(me.phone);
    return ProfileEditState(name: name, phone: phone, savedName: name, savedPhone: phone);
  }

  /// Saves the name and phone; an invalid form only turns its fields red (no dialog, no request).
  Future<void> _onSubmitted(ProfileEditSubmitted event, Emitter<ProfileEditState> emit) async {
    // style-governor:exempt flutter-project-rules:validation-dialog — the field errors alone are enough here.
    if ((state.nameError ?? state.phoneError) != null) {
      emit(state.copyWith(showNameError: true, showPhoneError: true));
      return;
    }
    emit(state.copyWith(status: ScreenStatus.loading));
    try {
      await session.updateAccount(name: state.name.trim(), phone: PhoneFormatter.apiValue(state.fullPhone));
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

  /// Uploads the chosen photo and saves it to the account; the typed name and phone are left for "Saqlash".
  Future<void> _onPhotoPicked(ProfileEditPhotoPicked event, Emitter<ProfileEditState> emit) async {
    if (state.uploading) return;
    emit(state.copyWith(uploading: true));
    try {
      final file = await files.uploadPicked(event.photo);
      // Only the photo is sent: the name has its own rules and is saved by "Saqlash".
      await session.updateAccount(avatarId: file.id);
      emit(state.copyWith(uploading: false));
    } catch (e) {
      emit(state.copyWith(uploading: false, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()));
    }
  }
}
