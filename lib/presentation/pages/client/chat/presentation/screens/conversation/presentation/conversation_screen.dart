import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/chat_repository.dart';
import 'package:eco_task/infrastructure/repository/files_repository.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/infrastructure/repository/tasks_repository.dart';
import 'package:eco_task/presentation/public/dialogs/pick_source_sheet.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/widgets/smart_loading.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

import '../bloc/bloc.dart';
import 'parts/message_bubble.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/order_chat_bar.dart';

/// The chat of one order, opened from the order page: the thread of messages with the dispatcher and the responsible
/// people (newest at the bottom, live over the chat socket) and the input bar. Provides [ConversationBloc] over the
/// app-wide [ChatRepository].
class ConversationScreen extends StatelessWidget {
  /// Order whose chat to open.
  final String taskId;

  /// Builds the chat screen.
  const ConversationScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => ConversationBloc(
        repository: RepositoryProvider.of<ChatRepository>(ctx),
        files: RepositoryProvider.of<FilesRepository>(ctx),
        me: RepositoryProvider.of<SessionRepository>(ctx).user.value!.user,
        taskId: taskId,
      )..add(const ConversationStarted()),
      child: _ConversationView(taskId: taskId),
    );
  }
}

/// Renders the bar, the thread and the input.
class _ConversationView extends StatefulWidget {
  /// Order whose chat is shown (for the bar's code and people).
  final String taskId;

  /// Builds the body.
  const _ConversationView({required this.taskId});

  @override
  State<_ConversationView> createState() => _ConversationViewState();
}

/// Owns the input controller.
class _ConversationViewState extends State<_ConversationView> {
  /// Controller of the message field.
  final _input = TextEditingController();

  /// True while the input holds text, which activates the send button.
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(() {
      final has = _input.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// Sends the typed text, if any.
  void _send(ConversationBloc bloc) {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    bloc.add(ConversationMessageSent(text));
    _input.clear();
  }

  /// Picks photos and sends each as a message.
  Future<void> _attach(ConversationBloc bloc) async {
    for (final f in await PickSourceSheet.show(context)) {
      bloc.add(ConversationFileSent(f));
    }
  }

  @override
  Widget build(BuildContext context) {
    final meId = RepositoryProvider.of<SessionRepository>(context).user.value!.user.id;
    // The order was opened before the chat, so it is in the cache; a deep link to the chat simply has no chip.
    final order = RepositoryProvider.of<TasksRepository>(context).cachedTask(widget.taskId);
    return BlocConsumer<ConversationBloc, ConversationState>(
      listenWhen: (prev, cur) => cur.response != null || (cur.revoked && !prev.revoked),
      listener: (context, state) {
        if (state.response != null) showScreenResponse(context, state.response!);
        if (state.revoked && context.canPop()) context.pop();
      },
      builder: (context, state) {
        final bloc = context.read<ConversationBloc>();
        // Messages are listed newest-first because the list is reversed (it starts at the bottom).
        final rows = state.messages.reversed.toList();
        return Scaffold(
          backgroundColor: theme.background,
          resizeToAvoidBottomInset: true,
          body: Column(
            children: [
              OrderChatBar(code: order?.code ?? '', people: order?.assignees ?? const []),
              Expanded(
                child: state.conversation == null
                    ? (state.status.isError
                          ? ErrorState.of(state.failure, onRetry: () => bloc.add(const ConversationStarted()))
                          : Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: const SmartLoading(count: 5),
                            ))
                    : rows.isEmpty
                    ? EmptyView.tile(
                        icon: AppIcons.msg,
                        title: TrWords.coChatEmptyT.tr(),
                        message: TrWords.coChatEmptyD.tr(),
                      )
                    : ListView.builder(
                        reverse: true,
                        padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 10.h),
                        // One extra row at the top (the end of a reversed list) for the "older messages" button.
                        itemCount: rows.length + (state.hasMore ? 1 : 0),
                        itemBuilder: (context, i) {
                          if (i == rows.length) {
                            return Center(
                              child: TextButton(
                                onPressed: state.loadingOlder
                                    ? null
                                    : () => bloc.add(const ConversationOlderRequested()),
                                child: Text(TrWords.chatOlder.tr()),
                              ),
                            );
                          }
                          final m = rows[i];
                          final mine = m.sender.id == meId;
                          // The list is reversed, so a day's caption goes above its oldest message.
                          final firstOfDay = i == rows.length - 1 || !DateFormatter.sameDay(rows[i + 1].at, m.at);
                          return Column(
                            children: [
                              if (firstOfDay) DayPill(m.at),
                              MessageBubble(
                                message: m,
                                mine: mine,
                                showAuthor: true,
                                read: mine && m.id != 0 && m.id <= state.peerRead,
                                meId: meId,
                                onRetry: () => bloc.add(ConversationMessageRetried(m.clientMsgId)),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              if (!state.connected && state.status.isSuccess)
                Padding(
                  padding: EdgeInsets.only(bottom: 4.h),
                  child: Text(TrWords.chatOffline.tr(), style: theme.cardSubtitle.copyWith(color: theme.warn)),
                ),
              ChatInputBar(
                controller: _input,
                canSend: _hasText,
                uploading: state.uploading,
                onAttach: () => _attach(bloc),
                onSend: () => _send(bloc),
              ),
            ],
          ),
        );
      },
    );
  }
}
