import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/notification_model.dart';
import 'package:eco_task/domain/common/enums/notification_kind.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/public/widgets/smart_loading.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/presentation/routes/home_tab.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

import '../bloc/bloc.dart';
import 'widgets/notification_item.dart';

/// Pushed notifications inbox of the admin (opened from the dashboard bell): flat rows (unread ones tinted with a dot)
/// and a "mark all read" action; a tap opens what the entry is about. Provides [NotificationsBloc].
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

  /// Opens what [n] is about: its task when it names one, otherwise the section matching its kind.
  void _open(BuildContext context, NotificationModel n) {
    if (n.taskId.isNotEmpty) {
      context.push(Routes.taskDetail.of(n.taskId));
      return;
    }
    switch (n.kind) {
      case NotificationKind.review:
        // Results awaiting a decision are found in the tasks tab.
        homeTab.value = 1;
        context.go(Routes.home.path);
      case NotificationKind.expense:
        // Expenses are reviewed inside the task they belong to; the tasks tab lists what awaits a decision.
        homeTab.value = 1;
        context.go(Routes.home.path);
      case NotificationKind.request:
        context.push(Routes.clients.path);
      default:
        break;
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
          // The inbox is one flat white sheet; an empty one sits on the page color.
          backgroundColor: state.items.isEmpty ? theme.background : theme.cardColor,
          body: Column(
            children: [
              InnerBar(
                title: TrWords.ntfTitle.tr(),
                actions: [
                  // An empty inbox has nothing to mark, so no button at all.
                  if (state.items.isNotEmpty)
                    Semantics(
                      button: true,
                      label: TrWords.ntfMarkAllA11y.tr(),
                      child: HeaderAction(
                        icon: AppIcons.checks,
                        color: hasUnread ? theme.primary : theme.primary.withValues(alpha: 0.35),
                        onTap: () {
                          if (hasUnread) bloc.add(const NotificationsMarkedRead());
                        },
                      ),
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
                        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
                        gap: 0,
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
                          for (final (i, n) in state.items.indexed)
                            NotificationItem(
                              title: n.kind.title(n.titleArgs),
                              time: DateFormatter.inboxTime(n.at),
                              message: n.kind.body(n.bodyArgs),
                              unread: !n.isRead,
                              divider: i < state.items.length - 1,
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
