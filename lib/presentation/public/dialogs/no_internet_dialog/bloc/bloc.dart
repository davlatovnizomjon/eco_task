import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/infrastructure/repository/support_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives the no-internet dialog: "Qayta urinish" sends a real request to the API; only when the server answers does the
/// dialog report `online` (and close). While it stays unreachable the dialog stays open.
class NoInternetBloc extends Bloc<NoInternetEvent, NoInternetState> {
  /// Source of the reachability check; owned by the app root.
  final SupportRepository repository;

  /// Shortest time the spinner shows, so a quick failure is still visible to the user.
  static const minChecking = Duration(milliseconds: 500);

  /// Wires the handler of the dialog.
  NoInternetBloc({required this.repository}) : super(const NoInternetState()) {
    on<NoInternetRetried>(_onRetried);
  }

  /// Checks the connection once; ignored while a check is already running.
  Future<void> _onRetried(NoInternetRetried event, Emitter<NoInternetState> emit) async {
    if (state.checking) return;
    emit(const NoInternetState(checking: true));
    final (online, _) = await (repository.isReachable(), Future<void>.delayed(minChecking)).wait;
    emit(NoInternetState(online: online, stillOffline: !online));
  }
}
