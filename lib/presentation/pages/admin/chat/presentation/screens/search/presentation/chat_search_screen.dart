import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/chat_message.dart';
import 'package:eco_task/infrastructure/repository/chat_repository.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

import '../bloc/bloc.dart';

/// Search inside a room: the field in the bar and a card per matching message with the match highlighted.
class ChatSearchScreen extends StatelessWidget {
  /// Room searched.
  final String conversationId;

  /// Builds the screen.
  const ChatSearchScreen({super.key, required this.conversationId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          ChatSearchBloc(repository: RepositoryProvider.of<ChatRepository>(ctx), conversationId: conversationId),
      child: const _SearchView(),
    );
  }
}

/// Renders the field and the results.
class _SearchView extends StatefulWidget {
  /// Builds the view.
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

/// Owns the debounce.
class _SearchViewState extends State<_SearchView> {
  /// Delays the request until typing pauses.
  Timer? _debounce;

  /// Text of the search field.
  final _field = TextEditingController();

  @override
  void dispose() {
    _debounce?.cancel();
    _field.dispose();
    super.dispose();
  }

  /// [text] with every occurrence of [needle] marked.
  Widget _marked(String text, String needle) {
    final style = theme.cardSubtitle.copyWith(fontSize: 14.sp);
    final lower = text.toLowerCase(), find = needle.toLowerCase();
    final spans = <TextSpan>[];
    var from = 0;
    while (find.isNotEmpty) {
      final at = lower.indexOf(find, from);
      if (at < 0) break;
      spans.add(TextSpan(text: text.substring(from, at)));
      spans.add(
        TextSpan(
          text: text.substring(at, at + find.length),
          style: TextStyle(backgroundColor: theme.warnBg, color: theme.text),
        ),
      );
      from = at + find.length;
    }
    spans.add(TextSpan(text: text.substring(from)));
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// One result; a tap goes back to the room.
  Widget _card(BuildContext context, ChatMessage m, String needle, String meId) => CardWidget(
    onTap: () => context.pop(),
    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
    decoration: theme.panelDecor.copyWith(borderRadius: 16.circular),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UserAvatar(m.sender, size: 40.w),
        12.w.width,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      m.sender.id == meId ? TrWords.admMe.tr() : m.sender.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textStyle.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(DateFormatter.ago(m.at), style: theme.cardSubtitle.copyWith(fontSize: 12.sp)),
                ],
              ),
              3.h.height,
              _marked(m.body, needle),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final meId = RepositoryProvider.of<SessionRepository>(context).user.value!.user.id;
    return BlocConsumer<ChatSearchBloc, ChatSearchState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<ChatSearchBloc>();
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(
                center: Container(
                  height: 44.h,
                  padding: EdgeInsets.only(left: 12.w, right: 8.w),
                  decoration: BoxDecoration(
                    color: theme.cardColorLight,
                    borderRadius: 14.circular,
                    border: Border.all(color: theme.primary, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      AppIcon(AppIcons.search, size: 20.sp, color: theme.textSecondary),
                      8.w.width,
                      Expanded(
                        child: TextField(
                          controller: _field,
                          autofocus: true,
                          style: theme.textStyle.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w400),
                          cursorColor: theme.primary,
                          onChanged: (v) {
                            setState(() {});
                            _debounce?.cancel();
                            _debounce = Timer(const Duration(milliseconds: 350), () => bloc.add(ChatSearchChanged(v)));
                          },
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            hintText: TrWords.admSearchMsg.tr(),
                            hintStyle: theme.cardSubtitle.copyWith(fontSize: 16.sp),
                          ),
                        ),
                      ),
                      if (_field.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _field.clear();
                            setState(() {});
                            bloc.add(const ChatSearchChanged(''));
                          },
                          child: AppIcon(AppIcons.xc, size: 20.sp, color: theme.grayText),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: state.status == ScreenStatus.initial
                    ? const SizedBox.shrink()
                    : state.status.isLoading
                    ? const Center(child: CircularProgressIndicator.adaptive())
                    : state.status.isError
                    ? ErrorState.of(null, onRetry: () => bloc.add(ChatSearchChanged(state.text)))
                    : state.results.isEmpty
                    ? EmptyView.tile(icon: AppIcons.search, title: TrWords.admSearchNothing.tr(), message: '')
                    : ListView(
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                        children: [
                          Text(TrWords.admResultsFor.tr(args: [state.text]), style: theme.cardSubtitle),
                          8.h.height,
                          for (final m in state.results) ...[_card(context, m, state.text, meId), 8.h.height],
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
