import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/notification_kind.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/task_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/notification_model.dart';
import 'package:eco_task/infrastructure/repository/app_update_repository.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/public/widgets/round_empty_state.dart';
import 'package:eco_task/presentation/public/widgets/smart_loading.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

import '../bloc/bloc.dart';
import 'dialogs/notification_sheet.dart';
import 'widgets/notification_item.dart';

/// Notifications of the client, opened from the menu: flat rows (unread ones tinted with a green dot) and a "mark all
/// read" action. A tap opens the entry in a sheet with one button when it leads somewhere: the order, a new order, or the
/// app's store page. Provides [NotificationsBloc].
class NotificationsScreen extends StatelessWidget {
  /// Builds the screen.
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => NotificationsBloc(
        repository: RepositoryProvider.of<NotificationsRepository>(ctx),
        updates: RepositoryProvider.of<AppUpdateRepository>(ctx),
      )..add(const NotificationsStarted()),
      child: const _NotificationsView(),
    );
  }
}

/// Renders the bar and the entries.
class _NotificationsView extends StatelessWidget {
  /// Builds the view.
  const _NotificationsView();

  /// Wording of [n] for a client: a finished or dropped order says so itself instead of the generic "status changed".
  static (String, String) _texts(NotificationModel n) {
    if (n.kind == NotificationKind.taskStatus && n.titleArgs.length > 1) {
      final order = n.titleArgs.first;
      switch (TaskStatus.fromJson(n.titleArgs[1])) {
        case TaskStatus.done:
          return (TrWords.coNtfDoneT.tr(), TrWords.coNtfDoneB.tr(args: [order]));
        case TaskStatus.canc || TaskStatus.fail:
          return (TrWords.coNtfCanceledT.tr(), TrWords.coNtfCanceledB.tr(args: [order]));
        default:
          break;
      }
    }
    if (n.kind == NotificationKind.orderConfirmed && n.bodyArgs.isNotEmpty) {
      return (n.kind.title(n.titleArgs), TrWords.coNtfConfirmedB.tr(args: [n.bodyArgs.first]));
    }
    return (n.kind.title(n.titleArgs), n.kind.body(n.bodyArgs));
  }

  /// Opens [n] in its sheet and marks it read.
  void _open(BuildContext context, NotificationModel n) {
    final bloc = context.read<NotificationsBloc>()..add(NotificationsMarkedRead(id: n.id));
    final (title, message) = _texts(n);
    final (String label, VoidCallback? action) = switch (n.kind) {
      NotificationKind.appUpdate => (TrWords.coNtfUpdate.tr(), () => bloc.add(const NotificationsStoreRequested())),
      NotificationKind.promo ||
      NotificationKind.profileVerified => (TrWords.coOrderBtn.tr(), () => context.pushReplacement(Routes.taskNew.path)),
      _ when n.taskId.isNotEmpty => (TrWords.coGoOrder.tr(), () => context.push(Routes.taskDetail.of(n.taskId))),
      _ => ('', null),
    };
    NotificationSheet.show(
      context,
      time: DateFormatter.inboxStamp(n.at),
      title: title,
      message: message,
      actionLabel: label,
      onAction: action,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotificationsBloc, NotificationsState>(
      listenWhen: (prev, cur) => cur.response != null || cur.storeUrl != null,
      listener: (context, state) async {
        if (state.response != null) return showScreenResponse(context, state.response!);
        var opened = false;
        try {
          opened = await launchUrl(Uri.parse(state.storeUrl!), mode: LaunchMode.externalApplication);
        } catch (_) {
          // Reported below, like a refused launch.
        }
        if (!opened && context.mounted) showScreenResponse(context, const UnExpectedErrorResponse());
      },
      builder: (context, state) {
        final bloc = context.read<NotificationsBloc>();
        final hasUnread = state.items.any((n) => !n.isRead);
        final loading = state.items.isEmpty && (state.status.isLoading || state.status == ScreenStatus.initial);
        return Scaffold(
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
                        errorPlaceholder: ErrorState.of(
                          state.failure,
                          onRetry: () => bloc.add(const NotificationsStarted()),
                        ),
                        emptyPlaceholder: RoundEmptyState(
                          icon: AppIcons.bell,
                          title: TrWords.coNtfEmptyT.tr(),
                          message: TrWords.coNtfEmptyD.tr(),
                        ),
                        children: [
                          for (final (i, n) in state.items.indexed)
                            NotificationItem(
                              title: _texts(n).$1,
                              time: DateFormatter.inboxTime(n.at),
                              message: _texts(n).$2,
                              unread: !n.isRead,
                              divider: i < state.items.length - 1,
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
