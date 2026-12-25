import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/notification_model.dart';
import 'package:eco_task/domain/common/enums/notification_kind.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/presentation/pages/admin/main/presentation/widgets/admin_bar.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/public/widgets/smart_loading.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/presentation/routes/home_tab.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

import '../bloc/bloc.dart';
import 'dialogs/notification_sheet.dart';
import 'notification_texts.dart';
import 'widgets/notification_item.dart';

/// Pushed notifications inbox of the admin (boards 1.10, 1.11; opened from the home page's bell): cards, the unread ones
/// with a green dot, and a "mark all read" action; a tap opens what the entry is about, or the entry in full. Provides [NotificationsBloc].
class NotificationsScreen extends StatelessWidget {
  /// Builds the screen.
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          NotificationsBloc(repository: RepositoryProvider.of<NotificationsRepository>(ctx))
            ..add(const NotificationsStarted()),
      child: const _NotificationsView(),
    );
  }
}

/// Renders the bar and the cards.
class _NotificationsView extends StatelessWidget {
  /// Builds the view.
  const _NotificationsView();

  /// Opens [n]: finished work and entries that lead nowhere show in a sheet, the others open their task or section.
  Future<void> _open(BuildContext context, NotificationModel n) async {
    if (n.isFinished) {
      final toTask = await NotificationSheet.show(context, n);
      if (toTask && context.mounted) context.push(Routes.taskDetail.of(n.taskId));
      return;
    }
    if (n.taskId.isNotEmpty) {
      context.push(Routes.taskDetail.of(n.taskId));
      return;
    }
    switch (n.kind) {
      case NotificationKind.expense:
        // Expenses are reviewed inside the task they belong to; the tasks tab lists what awaits a decision.
        homeTab.value = 1;
        context.go(Routes.home.path);
      case NotificationKind.request:
        context.push(Routes.clients.path);
      default:
        await NotificationSheet.show(context, n);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotificationsBloc, NotificationsState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<NotificationsBloc>();
        final hasUnread = state.items.any((n) => !n.isRead);
        final loading = state.items.isEmpty && (state.status.isLoading || state.status == ScreenStatus.initial);
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              AdminBar(
                title: TrWords.ntfTitle.tr(),
                leading: AdminBarAction(
                  icon: AppIcons.left,
                  label: MaterialLocalizations.of(context).backButtonTooltip,
                  onTap: () => Navigator.maybePop(context),
                ),
                actions: [
                  // An empty inbox has nothing to mark, so no button at all.
                  if (state.items.isNotEmpty)
                    AdminBarAction(
                      icon: AppIcons.checkAll,
                      label: TrWords.ntfMarkAllA11y.tr(),
                      color: hasUnread ? null : theme.text.withValues(alpha: 0.35),
                      onTap: () {
                        if (hasUnread) bloc.add(const NotificationsMarkedRead());
                      },
                    ),
                ],
              ),
              Expanded(
                child: loading
                    ? Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: const SmartLoading(count: 4),
                      )
                    : RefreshList(
                        exactPadding: true,
                        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h + MediaQuery.of(context).padding.bottom),
                        gap: 10,
                        onRefresh: () async {
                          bloc.add(const NotificationsRefreshed());
                          await bloc.stream.firstWhere((s) => !s.refreshing);
                        },
                        onLoadMore: () => bloc.add(const NotificationsMoreRequested()),
                        isLoadingMore: state.isLoadingMore,
                        isError: state.status.isError,
                        errorPlaceholder: EmptyView.tile(
                          icon: AppIcons.wifioff,
                          tone: StatusTone.error,
                          title: TrWords.ntfErrT.tr(),
                          message: TrWords.ntfErrD.tr(),
                          onRetry: () => bloc.add(const NotificationsStarted()),
                        ),
                        emptyPlaceholder: EmptyView.tile(
                          icon: AppIcons.bell,
                          title: TrWords.ntfEmpty.tr(),
                          message: TrWords.ntfEmptyDesc.tr(),
                        ),
                        children: [
                          for (final n in state.items)
                            NotificationItem(
                              title: n.adminTitle,
                              time: DateFormatter.full(n.at),
                              message: n.adminBody,
                              unread: !n.isRead,
                              onTap: () {
                                bloc.add(NotificationsMarkedRead(id: n.id));
                                _open(context, n);
                              },
                            ),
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
