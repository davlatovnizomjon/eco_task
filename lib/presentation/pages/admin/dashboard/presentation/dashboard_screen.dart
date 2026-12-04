import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/dashboard_summary.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/infrastructure/repository/reports_repository.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/presentation/public/widgets/large_title_header.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/public/widgets/section_head.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/presentation/routes/home_tab.dart';

import '../bloc/bloc.dart';
import 'widgets/efficiency_card.dart';
import 'widgets/link_rows_card.dart';
import 'widgets/my_tasks_stack.dart';
import 'widgets/quick_actions.dart';
import 'widgets/stat_tiles.dart';

/// Admin home tab: greeting header (the avatar opens the side menu), the admin's own tasks, the team's weekly
/// efficiency, task counters, quick actions and what waits for approval. Provides [DashboardBloc].
class DashboardScreen extends StatelessWidget {
  /// Builds the dashboard.
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          DashboardBloc(repository: RepositoryProvider.of<ReportsRepository>(ctx))..add(const DashboardStarted()),
      child: const _DashboardView(),
    );
  }
}

/// Renders the header and the summary sections.
class _DashboardView extends StatelessWidget {
  /// Builds the dashboard body.
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    final me = RepositoryProvider.of<SessionRepository>(context).user.value!.user;
    final unread = RepositoryProvider.of<NotificationsRepository>(context).unread;
    return BlocConsumer<DashboardBloc, DashboardState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<DashboardBloc>();
        final summary = state.summary;
        return Column(
          children: [
            LargeTitleHeader(
              title: me.name,
              custom: Row(
                children: [
                  GestureDetector(
                    // The avatar opens the shell's side menu.
                    onTap: () => Scaffold.of(context).openDrawer(),
                    child: UserAvatar(me.ref, size: 44.w),
                  ),
                  12.w.width,
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(TrWords.dashGreet.tr(), style: theme.cardSubtitle),
                        Text(
                          me.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textStyle.copyWith(
                            fontSize: 18.sp,
                            height: 22 / 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: unread,
                    builder: (context, count, _) => HeaderAction(
                      icon: AppIcons.bell,
                      badge: count,
                      onTap: () => context.push(Routes.notifications.path),
                    ),
                  ),
                  // The menu button: the same side menu the avatar opens.
                  HeaderAction(icon: AppIcons.burger, onTap: () => Scaffold.of(context).openDrawer()),
                ],
              ),
            ),
            Expanded(
              child: summary == null && state.status.isError
                  ? EmptyView(
                      title: TrWords.cLoadFailed.tr(),
                      message: TrWords.cLoadFailedDesc.tr(),
                      icon: AppIcons.alert,
                      onRetry: () => bloc.add(const DashboardStarted()),
                    )
                  : summary == null
                  // Loading: the page keeps its shape and only the values shimmer (no pull-to-refresh yet).
                  ? ListView(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 120.h),
                      children: [Column(spacing: 14.h, children: _blocks(context, null))],
                    )
                  : RefreshList(
                      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 120.h),
                      gap: 14,
                      onRefresh: () async {
                        bloc.add(const DashboardRefreshed());
                        await bloc.stream.firstWhere((s) => !s.refreshing);
                      },
                      children: _blocks(context, summary),
                    ),
            ),
          ],
        );
      },
    );
  }

  /// A titled block: the heading (15 px, [top] px of extra space above it, as the board spaces them) and 10 px below it.
  Widget _section(String title, double top, Widget child) => Padding(
    padding: EdgeInsets.only(top: top.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [SectionHead(title, size: 15), 10.h.height, child],
    ),
  );

  /// Sections of the home page; the own-tasks block is left out when the admin has none (and while loading). A null
  /// [summary] draws every value as a shimmer.
  List<Widget> _blocks(BuildContext context, DashboardSummary? summary) {
    /// Switches the shell to the tasks tab.
    void openTasks() => homeTab.value = 1;
    return [
      if (summary != null && summary.mine.isNotEmpty) MyTasksStack(tasks: summary.mine),
      EfficiencyCard(
        loading: summary == null,
        total: summary?.weekTotal ?? 0,
        percent: summary?.weekPercent ?? 0,
        delta: summary?.weekDelta ?? 0,
        // The reports are the shell's fourth tab.
        onTap: () => homeTab.value = 3,
      ),
      StatTiles(summary: summary, onTap: openTasks),
      _section(TrWords.admQuick.tr(), 2, QuickActions(staff: summary?.staffCount, clients: summary?.clientCount)),
      _section(TrWords.dashPending.tr(), 10, _pending(summary, openTasks)),
    ];
  }

  /// What waits for approval: the shimmering rows while loading, the "all fine" card when nothing waits, else the two
  /// tappable rows with their counters.
  Widget _pending(DashboardSummary? summary, VoidCallback openTasks) {
    if (summary == null) return const LinkRowsLoading();
    if (summary.pendingNew + summary.pendingClient == 0) {
      return CardWidget(
        padding: 14.w.all,
        decoration: theme.panelDecor,
        child: Row(
          children: [
            AppIcon.tile(AppIcons.checkc, tone: StatusTone.primary, size: 44),
            12.w.width,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(TrWords.admPendingOk.tr(), style: theme.textStyle.copyWith(fontWeight: FontWeight.w600)),
                  2.h.height,
                  Text(TrWords.admPendingOkD.tr(), style: theme.cardSubtitle),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return LinkRowsCard(
      rows: [
        (
          icon: AppIcons.tasks,
          tone: StatusTone.primary,
          title: TrWords.dashPendingNew.tr(),
          subtitle: TrWords.dashPendingNewD.tr(),
          badge: summary.pendingNew,
          onTap: openTasks,
        ),
        (
          icon: AppIcons.user,
          tone: StatusTone.info,
          title: TrWords.admPendingOrders.tr(),
          subtitle: TrWords.admPendingOrdersD.tr(),
          badge: summary.pendingClient,
          onTap: openTasks,
        ),
      ],
    );
  }
}
