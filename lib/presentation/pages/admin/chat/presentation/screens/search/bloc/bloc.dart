import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/chat_message.dart';
import 'package:eco_task/infrastructure/repository/chat_repository.dart';

part 'event.dart';
part 'state.dart';

/// Searches the messages of one room.
class ChatSearchBloc extends Bloc<ChatSearchEvent, ChatSearchState> {
  /// Chat requests; owned by the app root.
  final ChatRepository repository;

  /// Room searched.
  final String conversationId;

  /// Wires the handler.
  ChatSearchBloc({required this.repository, required this.conversationId}) : super(const ChatSearchState()) {
    on<ChatSearchChanged>(_onChanged);
  }

  /// Blank text clears the results; a late answer for an older text is dropped.
  Future<void> _onChanged(ChatSearchChanged event, Emitter<ChatSearchState> emit) async {
    final text = event.text.trim();
    if (text.isEmpty) {
      emit(const ChatSearchState());
      return;
    }
    emit(ChatSearchState(status: ScreenStatus.loading, text: text));
    try {
      final results = await repository.searchMessages(conversationId, text);
      if (state.text != text) return;
      emit(ChatSearchState(status: ScreenStatus.success, text: text, results: results));
    } catch (e) {
      if (state.text != text) return;
      emit(
        ChatSearchState(
          status: ScreenStatus.error,
          text: text,
          response: e is ScreenResponse ? e : const UnExpectedErrorResponse(),
        ),
      );
    }
  }
}
