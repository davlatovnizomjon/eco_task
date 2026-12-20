import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/reports_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives the download sheet: fetches the Excel file of the chosen report and hands its bytes to the screen.
class ExportBloc extends Bloc<ExportEvent, ExportState> {
  /// Data source of the files; owned by the app root.
  final ReportsRepository repository;

  /// Wires the handler.
  ExportBloc({required this.repository}) : super(const ExportState()) {
    on<ExportRequested>(_onRequested);
  }

  /// Downloads [ExportRequested.kind]; one download at a time.
  Future<void> _onRequested(ExportRequested event, Emitter<ExportState> emit) async {
    if (state.busy != null) return;
    emit(ExportState(busy: event.kind));
    try {
      final bytes = await repository.downloadFile(event.kind);
      emit(ExportState(file: (name: '${event.kind}.xlsx', bytes: bytes)));
    } catch (e) {
      emit(ExportState(response: e is ScreenResponse ? e : const UnExpectedErrorResponse()));
    }
  }
}
