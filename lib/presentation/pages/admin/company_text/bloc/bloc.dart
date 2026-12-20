import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/company_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives the editor of one public text (boards 5.11–5.13): loads what is published, keeps the edits and publishes them.
class CompanyTextBloc extends Bloc<CompanyTextEvent, CompanyTextState> {
  /// Data source of the texts; owned by the app root.
  final CompanyRepository repository;

  /// Which text is edited: `about`, `terms` or `privacy`.
  final String kind;

  /// Wires the handlers.
  CompanyTextBloc({required this.repository, required this.kind}) : super(const CompanyTextState()) {
    on<CompanyTextStarted>(_onStarted);
    on<CompanyTextEdited>(
      (event, emit) => emit(
        state.copyWith(title: event.title, message: event.message, instagram: event.instagram, status: _idle(state)),
      ),
    );
    on<CompanyTextSaved>(_onSaved);
  }

  /// Back to the editable state after an edit (a finished save is forgotten).
  static ScreenStatus _idle(CompanyTextState state) =>
      state.status == ScreenStatus.success ? ScreenStatus.initial : state.status;

  /// Loads the published text into the form.
  Future<void> _onStarted(CompanyTextStarted event, Emitter<CompanyTextState> emit) async {
    emit(state.copyWith(status: ScreenStatus.loading));
    try {
      final text = await repository.getText(kind);
      emit(
        CompanyTextState(
          status: ScreenStatus.initial,
          loaded: true,
          title: text.title,
          message: text.message,
          instagram: text.instagram,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: ScreenStatus.error, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()),
      );
    }
  }

  /// Publishes the edited text.
  Future<void> _onSaved(CompanyTextSaved event, Emitter<CompanyTextState> emit) async {
    if (state.message.trim().isEmpty || state.status.isLoading) return;
    emit(state.copyWith(status: ScreenStatus.loading, saved: false));
    try {
      await repository.saveText(
        kind,
        title: state.title.trim(),
        message: state.message.trim(),
        instagram: kind == 'about' ? state.instagram.trim() : null,
      );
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
