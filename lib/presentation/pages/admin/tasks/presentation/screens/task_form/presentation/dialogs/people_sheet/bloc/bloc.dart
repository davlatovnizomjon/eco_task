import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/user_role.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/app_user.dart';
import 'package:eco_task/infrastructure/repository/team_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives the people picker: loads clients or employees for the typed search and keeps the selection.
class PeopleBloc extends Bloc<PeopleEvent, PeopleState> {
  /// Directory source; owned by the app root.
  final TeamRepository repository;

  /// True to list clients (single choice), false for employees (many).
  final bool clients;

  /// Wires the handlers; [selected] are the ids ticked when the sheet opens.
  PeopleBloc({required this.repository, required this.clients, Set<String> selected = const {}})
    : super(PeopleState(selected: selected)) {
    on<PeopleSearched>(_onSearched);
    on<PeopleToggled>((event, emit) {
      final id = event.id;
      final next = clients
          ? {id}
          : (state.selected.contains(id) ? state.selected.difference({id}) : {...state.selected, id});
      emit(state.copyWith(selected: next));
    });
  }

  /// Loads the list for the text; a late answer for an older text is dropped. Only workers can be assigned.
  Future<void> _onSearched(PeopleSearched event, Emitter<PeopleState> emit) async {
    emit(state.copyWith(status: ScreenStatus.loading, search: event.text));
    try {
      final page = await repository.getUsers(clients: clients, search: event.text);
      if (state.search != event.text) return;
      emit(
        state.copyWith(
          status: ScreenStatus.success,
          people: [
            for (final u in page.items)
              if (clients || u.role == UserRole.worker) u,
          ],
        ),
      );
    } catch (e) {
      if (state.search != event.text) return;
      emit(
        state.copyWith(status: ScreenStatus.error, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()),
      );
    }
  }
}
