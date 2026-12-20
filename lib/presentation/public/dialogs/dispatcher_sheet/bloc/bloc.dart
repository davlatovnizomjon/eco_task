import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/infrastructure/dto/models/support_contact.dart';
import 'package:eco_task/infrastructure/repository/support_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives the dispatcher sheet shared by every role and the maintenance screen. The contacts are requested
/// (`GET support/`) only while none are known: once an answer arrived the repository remembers it, later openings show it
/// at once and send no request.
class DispatcherBloc extends Bloc<DispatcherEvent, DispatcherState> {
  /// Data source of the contacts; owned by the app root.
  final SupportRepository repository;

  /// Shortest time the loading state is shown, so a fast answer does not flash by while the sheet slides open.
  static const minLoading = Duration(milliseconds: 600);

  /// Wires the handler of the sheet.
  DispatcherBloc({required this.repository}) : super(const DispatcherState()) {
    on<DispatcherStarted>(_onStarted);
  }

  /// Known contacts are shown without a request; otherwise loading first, then the contacts (possibly empty) or the
  /// retry state.
  Future<void> _onStarted(DispatcherStarted event, Emitter<DispatcherState> emit) async {
    final known = repository.cached;
    if (known != null) {
      emit(DispatcherState(status: ScreenStatus.success, contact: known));
      return;
    }
    emit(const DispatcherState(status: ScreenStatus.loading));
    try {
      final (contact, _) = await (repository.getContact(), Future<void>.delayed(minLoading)).wait;
      emit(DispatcherState(status: ScreenStatus.success, contact: contact));
    } catch (_) {
      await Future<void>.delayed(minLoading);
      emit(const DispatcherState(status: ScreenStatus.error));
    }
  }
}
