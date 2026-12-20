import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/chat_kind.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/infrastructure/dto/models/chat_message.dart';
import 'package:eco_task/presentation/public/dialogs/action_menu.dart';
import 'package:eco_task/presentation/public/dialogs/confirm_dialog.dart';
import 'package:eco_task/presentation/public/toast/toast.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/helpers/voice_recorder.dart';
import 'package:eco_task/infrastructure/repository/chat_repository.dart';
import 'package:eco_task/infrastructure/repository/files_repository.dart';
import 'package:eco_task/helpers/media_picker.dart';
import 'package:eco_task/helpers/place_finder.dart';
import 'package:eco_task/presentation/public/widgets/shimmer_box.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

import '../bloc/bloc.dart';
import 'dialogs/attach_sheet.dart';
import 'dialogs/members_sheet.dart';
import 'dialogs/message_actions_sheet.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/chat_skeleton.dart';
import 'parts/message_bubble.dart';
import 'widgets/reply_quote.dart';
import 'widgets/pinned_banner.dart';

/// One conversation: the message thread (newest at the bottom), a banner while
/// the live link is down and the message input. Opened by conversation id, or
/// by task id for a task's discussion. Provides [ConversationBloc] over the
/// app-wide [ChatRepository].
class ConversationScreen extends StatelessWidget {
  /// Conversation to open; null when [taskId] is given.
  final String? conversationId;

  /// Task whose discussion to open; null when [conversationId] is given.
  final String? taskId;

  /// Builds the conversation screen.
  const ConversationScreen({super.key, this.conversationId, this.taskId})
    : assert((conversationId == null) != (taskId == null), 'pass exactly one of conversationId, taskId');

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => ConversationBloc(
        repository: RepositoryProvider.of<ChatRepository>(ctx),
        files: RepositoryProvider.of<FilesRepository>(ctx),
        me: RepositoryProvider.of<SessionRepository>(ctx).user.value!.user,
        conversationId: conversationId,
        taskId: taskId,
      )..add(const ConversationStarted()),
      child: const _ConversationView(),
    );
  }
}

/// Renders the thread and the input.
class _ConversationView extends StatefulWidget {
  /// Builds the body.
  const _ConversationView();

  @override
  State<_ConversationView> createState() => _ConversationViewState();
}

/// Owns the input controller.
class _ConversationViewState extends State<_ConversationView> {
  /// Controller of the message field.
  final _input = TextEditingController();

  /// The message being edited; null while composing a new one.
  ChatMessage? _editing;

  /// Records voice notes while the mic button is held.
  final _recorder = VoiceRecorder();

  /// Seconds recorded so far; null while not recording.
  int? _recordSeconds;

  /// True while the finger is slid away far enough to cancel the recording.
  bool _cancelling = false;

  /// True once the recording was locked by sliding up: it goes on after the finger is lifted.
  bool _locked = false;

  /// Ticks the recording clock.
  Timer? _clock;

  /// True while the input holds text, which swaps the mic button for "send".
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
    _clock?.cancel();
    _recorder.dispose();
    _input.dispose();
    super.dispose();
  }

  /// Sends the typed text, if any.
  void _send(ConversationBloc bloc) {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final editing = _editing;
    if (editing == null) {
      bloc.add(ConversationMessageSent(text));
    } else {
      if (text != editing.body) bloc.add(ConversationMessageEdited(editing.id, text));
      setState(() => _editing = null);
    }
    _input.clear();
  }

  /// Asks what to add, then sends photos or a document as messages, or the phone's position as a location message.
  Future<void> _attach(ConversationBloc bloc) async {
    final choice = await AttachSheet.show(context);
    if (choice == null || !mounted) return;
    try {
      switch (choice) {
        case AttachChoice.camera:
          for (final f in await MediaPicker.photos(camera: true)) {
            bloc.add(ConversationFileSent(f));
          }
        case AttachChoice.gallery:
          for (final f in await MediaPicker.photos()) {
            bloc.add(ConversationFileSent(f));
          }
        case AttachChoice.document:
          final f = await MediaPicker.document();
          if (f != null) bloc.add(ConversationFileSent(f));
        case AttachChoice.location:
          bloc.add(ConversationLocationSent(await PlaceFinder.current()));
      }
    } on PlaceUnavailable {
      if (mounted) showScreenResponse(context, MessageErrorResponse(TrWords.chatLocationFailed.tr()));
    } catch (_) {
      if (mounted) showScreenResponse(context, const UnExpectedErrorResponse());
    }
  }

  /// Starts a voice note, or records a video circle with the camera, depending on the mode.
  Future<void> _startRecording(ConversationBloc bloc) async {
    if (!await _recorder.start()) {
      if (mounted) showScreenResponse(context, MessageErrorResponse(TrWords.flMicDenied.tr()));
      return;
    }
    setState(() {
      _recordSeconds = 0;
      _cancelling = false;
      _locked = false;
    });
    _clock = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => _recordSeconds = (_recordSeconds ?? 0) + 1),
    );
  }

  /// Ends the voice note: sends it, or drops it when the finger was slid away.
  Future<void> _stopRecording(ConversationBloc bloc) async {
    if (_recordSeconds == null) return;
    _clock?.cancel();
    final discard = _cancelling;
    setState(() {
      _recordSeconds = null;
      _locked = false;
      _cancelling = false;
    });
    final file = await _recorder.stop(discard: discard);
    if (file != null) bloc.add(ConversationFileSent(file));
  }

  /// Opens the actions menu for [m] and runs the choice.
  Future<void> _actions(BuildContext context, ConversationBloc bloc, ChatMessage m, String meId, bool pinned) async {
    final isStaff = RepositoryProvider.of<SessionRepository>(context).user.value!.user.role.isBoss;
    final mine = m.sender.id == meId;
    final choice = await MessageActionsSheet.show(
      context,
      // The pressed message drawn as in the thread, without its own gestures.
      preview: IgnorePointer(
        child: MessageBubble(message: m, mine: mine, showAuthor: true, meId: meId),
      ),
      text: m.body,
      mine: mine,
      canEdit: mine && !m.deleted && m.body.isNotEmpty,
      canDelete: mine || isStaff,
      pinned: pinned,
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case MessageAction.reply:
        bloc.add(ConversationReplyChanged(m));
      case MessageAction.copy:
        showToast(context, TrWords.ch2Copied.tr(), kind: ToastKind.success);
      case MessageAction.edit:
        setState(() => _editing = m);
        _input.text = m.body;
      case MessageAction.pin:
        bloc.add(ConversationPinned(pinned ? null : m.id));
      case MessageAction.delete:
        await ConfirmDialog.show(
          context,
          icon: AppIcons.trash,
          title: TrWords.ch2DelT.tr(),
          message: TrWords.ch2DelD.tr(),
          confirmText: TrWords.ch2Delete.tr(),
          onConfirm: () async => bloc.add(ConversationMessageDeleted(m.id)),
        );
    }
  }

  /// The bar of the room (board 3.1): back, the round group tile with [title] over [subtitle], and the "⋯" [menu].
  Widget _header({required String title, required Widget subtitle, Widget? menu, VoidCallback? onTitle}) {
    return InnerBar(
      actions: [?menu],
      center: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTitle,
        child: Row(
          children: [
            AppIcon.tile(AppIcons.users, tone: StatusTone.primary, size: 40, circle: true),
            8.w.width,
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textStyle.copyWith(fontSize: 17.sp, height: 22 / 17, fontWeight: FontWeight.w700),
                  ),
                  subtitle,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The message bar at the bottom, wired to the typing, editing and recording state of this screen.
  Widget _inputBar(ConversationBloc bloc, {required bool uploading, List<Widget> above = const []}) {
    return ChatInputBar(
      controller: _input,
      canSend: _hasText || _editing != null,
      editing: _editing != null,
      recordSeconds: _recordSeconds,
      cancelling: _cancelling,
      locked: _locked,
      uploading: uploading,
      above: [
        ...above,
        if (_editing != null)
          Row(
            children: [
              AppIcon(AppIcons.edit, size: 16.sp, color: theme.primary),
              8.w.width,
              Expanded(
                child: Text(
                  TrWords.ch2Editing.tr(),
                  style: theme.textStyle.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w600, color: theme.primary),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() {
                  _editing = null;
                  _input.clear();
                }),
                child: AppIcon(AppIcons.x, size: 18.sp, color: theme.grayText),
              ),
            ],
          ),
      ],
      onAttach: () => _attach(bloc),
      onSend: () => _send(bloc),
      onRecordStart: () => _startRecording(bloc),
      onRecordMove: (drag) {
        if (_recordSeconds == null || _locked) return;
        // Sliding up far enough locks the recording; sliding left cancels it.
        if (drag.dy < -70) return setState(() => _locked = true);
        final cancel = drag.dx < -80;
        if (cancel != _cancelling) setState(() => _cancelling = cancel);
      },
      // A locked recording goes on after the finger is lifted; the trash and send buttons end it.
      onRecordEnd: () => _locked ? null : _stopRecording(bloc),
      onRecordDiscard: () {
        setState(() => _cancelling = true);
        _stopRecording(bloc);
      },
      onRecordSend: () => _stopRecording(bloc),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meId = RepositoryProvider.of<SessionRepository>(context).user.value!.user.id;
    return BlocConsumer<ConversationBloc, ConversationState>(
      listenWhen: (prev, cur) => cur.response != null || (cur.revoked && !prev.revoked),
      listener: (context, state) {
        if (state.response != null) showScreenResponse(context, state.response!);
        if (state.revoked && context.canPop()) context.pop();
      },
      builder: (context, state) {
        final bloc = context.read<ConversationBloc>();
        final conversation = state.conversation;
        if (conversation == null) {
          return Scaffold(
            backgroundColor: theme.cardColor,
            body: Column(
              children: [
                _header(title: TrWords.admChat.tr(), subtitle: const ShimmerBox(width: 64, height: 12, radius: 6)),
                Expanded(
                  child: state.status.isError
                      ? EmptyView(
                          title: TrWords.cLoadFailed.tr(),
                          message: TrWords.cLoadFailedDesc.tr(),
                          icon: AppIcons.alert,
                          onRetry: () => bloc.add(const ConversationStarted()),
                        )
                      : const ChatSkeleton(),
                ),
                _inputBar(bloc, uploading: false),
              ],
            ),
          );
        }
        // Messages are listed newest-first because the list is reversed (it starts at the bottom).
        final rows = state.messages.reversed.toList();
        final general = conversation.kind == ChatKind.general;
        final title = general
            ? TrWords.admChat.tr()
            : conversation.title.isEmpty
            ? TrWords.chatTaskChat.tr()
            : conversation.title;
        final subtitle = !state.connected
            ? TrWords.chatConnecting.tr()
            : TrWords.admOnlineN.tr(args: ['${state.online.length}']);
        void openMembers() =>
            MembersSheet.show(context, members: conversation.members, online: state.online, meId: meId);
        return Scaffold(
          backgroundColor: theme.cardColor,
          resizeToAvoidBottomInset: true,
          body: Column(
            children: [
              _header(
                title: title,
                subtitle: Text(subtitle, style: theme.cardSubtitle.copyWith(fontSize: 13.sp)),
                onTitle: general ? openMembers : null,
                menu: general
                    ? Semantics(
                        button: true,
                        label: TrWords.admChatMenuA11y.tr(),
                        child: HeaderAction(
                          icon: AppIcons.dotsV,
                          color: theme.text,
                          onTap: () => ActionMenu.show(context, [
                            (
                              icon: AppIcons.search,
                              label: TrWords.admMenuSearch.tr(),
                              danger: false,
                              onTap: () => context.push(Routes.chatSearch.of(conversation.id)),
                            ),
                            (
                              icon: AppIcons.image,
                              label: TrWords.admMenuMedia.tr(),
                              danger: false,
                              onTap: () => context.push(Routes.chatMedia.of(conversation.id)),
                            ),
                            (
                              icon: conversation.muted ? AppIcons.bell : AppIcons.bellOff,
                              label: (conversation.muted ? TrWords.admMenuUnmute : TrWords.admMenuMute).tr(),
                              danger: false,
                              onTap: () => bloc.add(ConversationMuted(!conversation.muted)),
                            ),
                            (icon: AppIcons.users, label: TrWords.admMembers.tr(), danger: false, onTap: openMembers),
                          ]),
                        ),
                      )
                    : null,
              ),
              if (conversation.pinned != null) PinnedBanner(text: conversation.pinned!.body),
              Expanded(
                child: rows.isEmpty
                    ? EmptyView.tile(
                        icon: AppIcons.msg,
                        title: TrWords.admChatEmptyT.tr(),
                        message: TrWords.admChatEmptyD.tr(),
                      )
                    : ListView.builder(
                        reverse: true,
                        padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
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
                                onReact: m.id == 0
                                    ? null
                                    : (e) => bloc.add(
                                        ConversationReacted(
                                          m.id,
                                          m.reactions.any((r) => r.emoji == e && r.userIds.contains(meId)) ? null : e,
                                        ),
                                      ),
                                onLongPress: m.id == 0 || m.deleted
                                    ? null
                                    : () => _actions(context, bloc, m, meId, conversation.pinned?.id == m.id),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              _inputBar(
                bloc,
                uploading: state.uploading,
                above: [
                  if (!state.connected && state.status.isSuccess)
                    Text(TrWords.chatOffline.tr(), style: theme.cardSubtitle.copyWith(color: theme.warn)),
                  if (state.replyingTo != null)
                    ReplyQuote(
                      reply: ChatReply(
                        id: state.replyingTo!.id,
                        senderName: state.replyingTo!.sender.name,
                        body: state.replyingTo!.body,
                        attachmentKind: state.replyingTo!.attachment?.kind,
                      ),
                      color: theme.primary,
                      onClose: () => bloc.add(const ConversationReplyChanged(null)),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
