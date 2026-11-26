import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/notification_kind.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/notification_model.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/notification_row.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/public/widgets/smart_loading.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

import '../bloc/bloc.dart';
import 'dialogs/notification_sheet.dart';

/// Notifications of the client, opened from the menu: a list of entries (tile, title and time, message, unread dot)
/// with a "mark all read" action. A tap opens the entry in a sheet; entries about an order offer "Buyurtmaga o‘tish", the
/// verified-profile entry offers "Buyurtma berish". Provides [NotificationsBloc].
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

/// Renders the bar and the entries.
class _NotificationsView extends StatelessWidget {
  /// Builds the view.
  const _NotificationsView();

  /// Opens [n] in its sheet and marks it read.
  void _open(BuildContext context, NotificationModel n) {
    context.read<NotificationsBloc>().add(NotificationsMarkedRead(id: n.id));
    final isOrder = n.taskId.isNotEmpty;
    final isProfile = n.kind == NotificationKind.profileVerified;
    NotificationSheet.show(
      context,
      icon: n.kind.icon,
      tone: n.kind.tone,
      title: n.kind.title(n.titleArgs),
      time: DateFormatter.ago(n.at),
      message: n.kind.body(n.bodyArgs),
      actionLabel: isOrder ? TrWords.coGoOrder.tr() : TrWords.coOrderBtn.tr(),
      onAction: isOrder
          ? () => context.push(Routes.taskDetail.of(n.taskId))
          : (isProfile ? () => context.pushReplacement(Routes.taskNew.path) : null),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotificationsBloc, NotificationsState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<NotificationsBloc>();
        final hasUnread = state.items.any((n) => !n.isRead);
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(
                title: TrWords.ntfTitle.tr(),
                actions: [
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
                child: state.items.isEmpty && state.status.isLoading
                    ? Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: const SmartLoading(count: 4),
                      )
                    : RefreshList(
                        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h + ScreenSize.bottomInset(context)),
                        gap: 0,
                        onRefresh: () async {
                          bloc.add(const NotificationsRefreshed());
                          await bloc.stream.firstWhere((s) => !s.refreshing);
                        },
                        onLoadMore: () => bloc.add(const NotificationsMoreRequested()),
                        isLoadingMore: state.isLoadingMore,
                        isError: state.status.isError,
                        errorPlaceholder: ErrorState.of(
                          state.failure,
                          onRetry: () => bloc.add(const NotificationsStarted()),
                        ),
                        emptyPlaceholder: EmptyView.tile(
                          icon: AppIcons.bell,
                          title: TrWords.ntfEmpty.tr(),
                          message: TrWords.ntfEmptyDesc.tr(),
                        ),
                        children: [
                          for (final (i, n) in state.items.indexed)
                            NotificationRow(
                              first: i == 0,
                              leading: AppIcon.tile(n.kind.icon, tone: n.kind.tone, size: 40),
                              title: n.kind.title(n.titleArgs),
                              time: DateFormatter.ago(n.at),
                              message: n.kind.body(n.bodyArgs),
                              unread: !n.isRead,
                              onTap: () => _open(context, n),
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
