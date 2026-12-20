import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/file_attachment.dart';
import 'package:eco_task/infrastructure/repository/chat_repository.dart';
import 'package:eco_task/presentation/public/dialogs/photo_viewer.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/widgets/auth_image.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/segmented_tabs.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

import '../../conversation/presentation/widgets/attachment_view.dart';
import '../bloc/bloc.dart';

/// "Fayllar va rasmlar": photos in a three-column grid, everything else as a list.
class ChatMediaScreen extends StatelessWidget {
  /// Room shown.
  final String conversationId;

  /// Builds the screen.
  const ChatMediaScreen({super.key, required this.conversationId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          ChatMediaBloc(repository: RepositoryProvider.of<ChatRepository>(ctx), conversationId: conversationId)
            ..add(const ChatMediaStarted()),
      child: const _MediaView(),
    );
  }
}

/// Renders the tabs and the chosen kind of file.
class _MediaView extends StatelessWidget {
  /// Builds the view.
  const _MediaView();

  /// Caption of the period [date] belongs to: "Shu hafta" for the last seven days, else the month and year.
  static String _period(DateTime? date) {
    if (date == null) return '';
    return DateTime.now().difference(date).inDays < 7 ? TrWords.tasksThisWeek.tr() : DateFormatter.monthYear(date);
  }

  /// [items] cut into runs of the same period, newest first (the list arrives newest first).
  static List<(String, List<FileAttachment>)> _groups(List<FileAttachment> items) {
    final groups = <(String, List<FileAttachment>)>[];
    for (final f in items) {
      final label = _period(f.createdAt);
      if (groups.isEmpty || groups.last.$1 != label) {
        groups.add((label, [f]));
      } else {
        groups.last.$2.add(f);
      }
    }
    return groups;
  }

  /// The photos: a three-column grid under each period caption.
  Widget _photos(BuildContext context, List<FileAttachment> photos) => ListView(
    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 34.h),
    children: [
      for (final (label, group) in _groups(photos)) ...[
        if (label.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 8.h),
            child: Text(label, style: theme.fieldLabel),
          ),
        GridView.builder(
          shrinkWrap: true,
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 6.w,
            crossAxisSpacing: 6.w,
          ),
          itemCount: group.length,
          itemBuilder: (context, i) => GestureDetector(
            onTap: () => PhotoViewer.show(
              context,
              count: photos.length,
              initial: photos.indexWhere((p) => p.id == group[i].id),
              files: photos,
            ),
            child: AuthImage(group[i].id, radius: 10.r),
          ),
        ),
        14.h.height,
      ],
    ],
  );

  /// The other files: one card of rows (tile, name, "size · date") under each period caption.
  Widget _files(BuildContext context, List<FileAttachment> files) => ListView(
    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 34.h),
    children: [
      for (final (label, group) in _groups(files)) ...[
        if (label.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 8.h),
            child: Text(label, style: theme.fieldLabel),
          ),
        CardWidget(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 2.h),
          decoration: theme.panelDecor.copyWith(borderRadius: 16.circular),
          child: Column(
            children: [
              for (final (i, f) in group.indexed)
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: i == 0 ? null : Border(top: BorderSide(color: theme.line, width: 0.5)),
                  ),
                  child: AttachmentView(file: f, color: theme.text),
                ),
            ],
          ),
        ),
        14.h.height,
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatMediaBloc, ChatMediaState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<ChatMediaBloc>();
        final photos = [
          for (final f in state.items)
            if (f.kind == FileKind.image) f,
        ];
        final others = [
          for (final f in state.items)
            if (f.kind != FileKind.image) f,
        ];
        final empty = state.showFiles ? others.isEmpty : photos.isEmpty;
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(title: TrWords.admMenuMedia.tr()),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                child: SegmentedTabs(
                  labels: [TrWords.admMediaPhotos.tr(), TrWords.admMediaFiles.tr()],
                  selected: state.showFiles ? 1 : 0,
                  onChanged: (i) => bloc.add(ChatMediaTabChanged(i == 1)),
                ),
              ),
              Expanded(
                child: state.status.isError
                    ? ErrorState.of(null, onRetry: () => bloc.add(const ChatMediaStarted()))
                    : state.status != ScreenStatus.success
                    ? const Center(child: CircularProgressIndicator.adaptive())
                    : empty
                    ? EmptyView.tile(icon: AppIcons.image, title: TrWords.admMediaEmpty.tr(), message: '')
                    : state.showFiles
                    ? _files(context, others)
                    : _photos(context, photos),
              ),
            ],
          ),
        );
      },
    );
  }
}
