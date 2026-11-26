import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives the client shell. When the home page opens it loads, next to the order list (its own bloc), the two things the
/// shell shows: the profile (the signed-in account) and the unread-notifications counter of the menu badge.
class MainBloc extends Bloc<MainEvent, MainState> {
  /// Owner of the reactive unread counter; owned by the app root.
  final NotificationsRepository repository;

  /// Signed-in session whose account (the profile) is reloaded; owned by the app root.
  final SessionRepository session;

  /// Wires the handler of the shell.
  MainBloc({required this.repository, required this.session}) : super(const MainState()) {
    on<MainStarted>(_onStarted);
  }

  /// Reloads the profile and the unread counter together; a failure is surfaced but never blocks the home page.
  Future<void> _onStarted(MainStarted event, Emitter<MainState> emit) async {
    final results = await Future.wait([
      session.refreshAccount().then<Object?>((_) => null, onError: (Object e) => e),
      repository.refreshUnread().then<Object?>((_) => null, onError: (Object e) => e),
    ]);
    final error = results.firstWhere((e) => e != null, orElse: () => null);
    if (error != null) {
      emit(state.copyWith(response: error is ScreenResponse ? error : const UnExpectedErrorResponse()));
    }
  }
}
