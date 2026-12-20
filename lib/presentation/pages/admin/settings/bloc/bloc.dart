import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/company_settings.dart';
import 'package:eco_task/infrastructure/repository/company_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives the settings tab: loads the company's switches and saves a change at once (the switch moves first, and goes
/// back with an error toast when the server refuses).
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  /// Data source of the switches; owned by the app root.
  final CompanyRepository repository;

  /// Wires the handlers.
  SettingsBloc({required this.repository}) : super(SettingsState(settings: repository.cachedSettings)) {
    on<SettingsStarted>(_onStarted);
    on<SettingsAutoChanged>((event, emit) => _save(emit, autoAccept: event.value));
    on<SettingsCurrencyChanged>((event, emit) => _save(emit, currency: event.value));
  }

  /// Loads the current switches; a failure keeps what is known.
  Future<void> _onStarted(SettingsStarted event, Emitter<SettingsState> emit) async {
    try {
      emit(SettingsState(settings: await repository.getSettings()));
    } catch (e) {
      emit(
        SettingsState(settings: state.settings, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()),
      );
    }
  }

  /// Shows the new value at once, saves it, and restores the old one when saving fails.
  Future<void> _save(Emitter<SettingsState> emit, {bool? autoAccept, String? currency}) async {
    final before = state.settings ?? const CompanySettings();
    emit(
      SettingsState(
        settings: before.copyWith(autoAccept: autoAccept, currency: currency),
      ),
    );
    try {
      emit(
        SettingsState(
          settings: await repository.saveSettings(autoAccept: autoAccept, currency: currency),
        ),
      );
    } catch (e) {
      emit(SettingsState(settings: before, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()));
    }
  }
}
