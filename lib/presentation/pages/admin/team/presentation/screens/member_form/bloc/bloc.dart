import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/user_role.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/app_user.dart';
import 'package:eco_task/infrastructure/dto/models/new_account.dart';
import 'package:eco_task/infrastructure/repository/team_repository.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

part 'event.dart';
part 'state.dart';

/// Drives the account form (boards 5.4–5.7, 5.14): opens a new staff or client account, or edits and deletes an
/// existing one. A new account signs in with its phone number; a temporary password is generated for it.
class MemberFormBloc extends Bloc<MemberFormEvent, MemberFormState> {
  /// Data source of the accounts; owned by the app root.
  final TeamRepository repository;

  /// True for a client account, false for staff.
  final bool client;

  /// Id of the account being edited; null when opening a new one.
  final String? editId;

  /// Wires the handlers of the form.
  MemberFormBloc({required this.repository, required this.client, this.editId})
    : super(MemberFormState(password: _generate())) {
    on<MemberFormChanged>(
      (event, emit) =>
          emit(state.copyWith(first: event.first, last: event.last, phone: event.phone, address: event.address)),
    );
    on<MemberFormRoleChanged>((event, emit) => emit(state.copyWith(role: event.value)));
    on<MemberFormSpecialtyChanged>((event, emit) => emit(state.copyWith(specialty: event.value)));
    on<MemberFormStarted>(_onStarted);
    on<MemberFormSubmitted>(_onSubmitted);
    on<MemberFormDeleted>(_onDeleted);
  }

  /// A random 4-digit + 1-letter temporary password.
  static String _generate() {
    final random = Random();
    return '${1000 + random.nextInt(9000)}${String.fromCharCode(97 + random.nextInt(26))}${random.nextInt(90) + 10}';
  }

  /// Loads the account being edited and fills the form with it.
  Future<void> _onStarted(MemberFormStarted event, Emitter<MemberFormState> emit) async {
    emit(state.copyWith(status: ScreenStatus.loading));
    try {
      final user = await repository.getUser(editId!);
      final words = user.name.trim().split(RegExp(r'\s+'));
      emit(
        state.copyWith(
          status: ScreenStatus.initial,
          seed: user,
          first: words.first,
          last: words.skip(1).join(' '),
          phone: user.phone,
          role: user.role == UserRole.assistant ? UserRole.assistant : UserRole.worker,
          specialty: user.specialty,
          address: user.team,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: ScreenStatus.error, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()),
      );
    }
  }

  /// Validates, then saves. A failed validation shows the first invalid field's message and flips `showErrors`.
  Future<void> _onSubmitted(MemberFormSubmitted event, Emitter<MemberFormState> emit) async {
    final invalid = state.firstError ?? state.phoneError;
    if (invalid != null) {
      emit(state.copyWith(showErrors: true, response: MessageErrorResponse(invalid)));
      return;
    }
    emit(state.copyWith(status: ScreenStatus.loading, showErrors: true));
    final name = '${state.first.trim()} ${state.last.trim()}'.trim();
    final phone = PhoneFormatter.apiValue(state.phone);
    try {
      if (editId != null) {
        final saved = await repository.updateUser(editId!, {
          'name': name,
          'phone': phone,
          if (client) 'team': state.address.trim() else ...{'role': state.role.name, 'specialty': state.specialty},
        });
        emit(state.copyWith(status: ScreenStatus.success, created: saved));
        return;
      }
      final created = await repository.addUser(
        NewAccount(
          // The phone's digits are the sign-in login of the new account.
          login: phone.replaceAll(RegExp(r'\D'), ''),
          name: name,
          phone: phone,
          role: client ? UserRole.client : state.role,
          team: client ? state.address.trim() : '',
          specialty: client ? '' : state.specialty,
          password: state.password,
        ),
      );
      emit(state.copyWith(status: ScreenStatus.success, created: created));
    } catch (e) {
      emit(
        state.copyWith(
          status: ScreenStatus.initial,
          response: e is ScreenResponse ? e : const UnExpectedErrorResponse(),
        ),
      );
    }
  }

  /// Deletes the account being edited.
  Future<void> _onDeleted(MemberFormDeleted event, Emitter<MemberFormState> emit) async {
    try {
      await repository.deleteUser(editId!);
      emit(state.copyWith(deleted: true));
    } catch (e) {
      emit(state.copyWith(response: e is ScreenResponse ? e : const UnExpectedErrorResponse()));
    }
  }
}
