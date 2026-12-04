import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/company_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives the announcement form (board 5.9): keeps the audience, the title and the text and sends them.
class AnnounceBloc extends Bloc<AnnounceEvent, AnnounceState> {
  /// Data source of announcements; owned by the app root.
  final CompanyRepository repository;

  /// Wires the handlers.
  AnnounceBloc({required this.repository}) : super(const AnnounceState()) {
    on<AnnounceAudienceChanged>((event, emit) => emit(state.copyWith(audience: event.value)));
    on<AnnounceTitleChanged>((event, emit) => emit(state.copyWith(title: event.value)));
    on<AnnounceBodyChanged>((event, emit) => emit(state.copyWith(body: event.value)));
    on<AnnounceSent>(_onSent);
  }

  /// Sends the announcement; a blank title or text only shows its message.
  Future<void> _onSent(AnnounceSent event, Emitter<AnnounceState> emit) async {
    if (!state.canSend || state.status.isLoading) return;
    emit(state.copyWith(status: ScreenStatus.loading));
    try {
      final recipients = await repository.announce(
        audience: state.audience,
        title: state.title.trim(),
        body: state.body.trim(),
      );
      emit(state.copyWith(status: ScreenStatus.success, recipients: recipients));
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
