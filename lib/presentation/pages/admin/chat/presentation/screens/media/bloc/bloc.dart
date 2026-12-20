import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/file_attachment.dart';
import 'package:eco_task/infrastructure/repository/chat_repository.dart';

part 'event.dart';
part 'state.dart';

/// Loads the files sent in one room and keeps the chosen tab.
class ChatMediaBloc extends Bloc<ChatMediaEvent, ChatMediaState> {
  /// Chat requests; owned by the app root.
  final ChatRepository repository;

  /// Room shown.
  final String conversationId;

  /// Wires the handlers.
  ChatMediaBloc({required this.repository, required this.conversationId}) : super(const ChatMediaState()) {
    on<ChatMediaStarted>(_onStarted);
    on<ChatMediaTabChanged>((event, emit) => emit(state.copyWith(showFiles: event.files)));
  }

  /// Takes the attachments of the newest messages that carry one.
  Future<void> _onStarted(ChatMediaStarted event, Emitter<ChatMediaState> emit) async {
    emit(state.copyWith(status: ScreenStatus.loading));
    try {
      final messages = await repository.mediaMessages(conversationId);
      emit(
        state.copyWith(
          status: ScreenStatus.success,
          items: [
            for (final m in messages)
              if (m.attachment != null) m.attachment!,
          ],
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: ScreenStatus.error, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()),
      );
    }
  }
}
