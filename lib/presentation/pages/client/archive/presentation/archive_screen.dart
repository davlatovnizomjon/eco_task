import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/tasks_repository.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/public/widgets/round_empty_state.dart';
import 'package:eco_task/presentation/public/widgets/segmented_tabs.dart';
import 'package:eco_task/presentation/public/widgets/task_card.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import '../bloc/bloc.dart';

/// "Buyurtmalar tarixi": the client's closed orders, newest first, under a back bar and three tabs (all, finished,
/// canceled). The tabs are pages, changed only by tapping a tab (no sideways swipe). The tab bar slides away
/// while the list is scrolled down and comes back as soon as it is scrolled up.
class ArchiveScreen extends StatefulWidget {
  /// Builds the screen.
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

/// Keeps the pages and the selected tab together.
class _ArchiveScreenState extends State<ArchiveScreen> {
  /// Moves between the tab pages.
  final _pages = PageController();

  /// Selected tab: 0 all, 1 finished, 2 canceled.
  int _tab = 0;

  /// False while the tab bar is hidden by scrolling down.
  bool _tabsShown = true;

  /// Hides or shows the tab bar by the direction of a list's scroll; the page's own sideways movement is ignored.
  bool _onScroll(UserScrollNotification scroll) {
    if (scroll.metrics.axis != Axis.vertical) return false;
    final shown = switch (scroll.direction) {
      // Down the list; a list barely longer than the screen keeps its bar.
      ScrollDirection.reverse => scroll.metrics.maxScrollExtent < 64.h,
      ScrollDirection.forward => true,
      ScrollDirection.idle => _tabsShown,
    };
    if (shown != _tabsShown) setState(() => _tabsShown = shown);
    return false;
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: theme.background,
      body: Column(
        children: [
          InnerBar(title: TrWords.coMenuArchive.tr()),
          // 12 under the app bar; the lists keep their own 12 on top, so the same 12 separates the tabs from the first card.
          // The bar folds up under the app bar when hidden.
          ClipRect(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeInOut,
              alignment: Alignment.bottomCenter,
              heightFactor: _tabsShown ? 1 : 0,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                child: SegmentedTabs.filled(
                  labels: [TrWords.coArchAll.tr(), TrWords.coArchDone.tr(), TrWords.coArchCanceled.tr()],
                  selected: _tab,
                  onChanged: (i) =>
                      _pages.animateToPage(i, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic),
                ),
              ),
            ),
          ),
          Expanded(
            child: NotificationListener<UserScrollNotification>(
              onNotification: _onScroll,
              child: PageView(
                controller: _pages,
                // Sideways swiping is off: only the tabs change the page.
                physics: const NeverScrollableScrollPhysics(),
                // A new page always arrives with the bar in view.
                onPageChanged: (i) => setState(() {
                  _tab = i;
                  _tabsShown = true;
                }),
                children: [for (var i = 0; i < 3; i++) _ArchivePage(tab: i)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One tab's list with its own [ArchiveBloc]; it stays alive, so coming back keeps its cards and scroll position.
class _ArchivePage extends StatefulWidget {
  /// Index of the tab.
  final int tab;

  /// Builds the page.
  const _ArchivePage({required this.tab});

  @override
  State<_ArchivePage> createState() => _ArchivePageState();
}

/// Provides the bloc and draws the list for the current [ArchiveState].
class _ArchivePageState extends State<_ArchivePage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocProvider(
      create: (ctx) =>
          ArchiveBloc(repository: RepositoryProvider.of<TasksRepository>(ctx), tab: widget.tab)
            ..add(const ArchiveStarted()),
      child: BlocConsumer<ArchiveBloc, ArchiveState>(
        listenWhen: (prev, cur) => cur.response != null,
        listener: (context, state) => showScreenResponse(context, state.response!),
        builder: (context, state) {
          final bloc = context.read<ArchiveBloc>();
          // The very first frame (before the load starts) already shows the skeleton.
          return state.status.isLoading || state.status == ScreenStatus.initial
              ? const TaskCardSkeleton()
              : RefreshList(
                  exactPadding: true,
                  padding: EdgeInsets.fromLTRB(
                    16.w,
                    12.h,
                    16.w,
                    24.h +
                        (Theme.of(context).platform == TargetPlatform.iOS
                            ? 0
                            : MediaQuery.of(context).viewPadding.bottom),
                  ),
                  onRefresh: () async {
                    bloc.add(const ArchiveRefreshed());
                    await bloc.stream.firstWhere((s) => !s.refreshing);
                  },
                  onLoadMore: () => bloc.add(const ArchiveMoreRequested()),
                  isLoadingMore: state.isLoadingMore,
                  isError: state.status.isError,
                  errorPlaceholder: ErrorState.of(state.failure, onRetry: () => bloc.add(const ArchiveStarted())),
                  emptyPlaceholder: RoundEmptyState(
                    icon: AppIcons.history,
                    title: TrWords.coArchEmptyT.tr(),
                    message: TrWords.coArchEmptyD.tr(),
                  ),
                  children: [
                    for (final task in state.items)
                      TaskCard(task: task, onTap: () => context.push(Routes.taskDetail.of(task.id))),
                  ],
                );
        },
      ),
    );
  }
}
