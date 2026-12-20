import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/tasks_repository.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import '../bloc/bloc.dart';
import 'widgets/admin_home_header.dart';
import 'widgets/admin_search_field.dart';
import 'widgets/admin_task_card.dart';
import 'widgets/admin_task_skeleton.dart';
import 'widgets/status_filter_menu.dart';

/// Admin home page (boards 1.1–1.9): the header, then — scrolling with the cards — the search field and the status
/// filter button, and the task cards with pull-to-refresh and paging. Provides [TasksBloc] over the app-wide
/// [TasksRepository].
class TasksScreen extends StatelessWidget {
  /// Builds the page.
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => TasksBloc(repository: RepositoryProvider.of<TasksRepository>(ctx))..add(const TasksStarted()),
      child: const _TasksView(),
    );
  }
}

/// Renders the header, the search row and the list.
class _TasksView extends StatefulWidget {
  /// Builds the view.
  const _TasksView();

  @override
  State<_TasksView> createState() => _TasksViewState();
}

/// Owns the search field, its debounce and the list's scroll position.
class _TasksViewState extends State<_TasksView> {
  /// Delays the search request until typing pauses.
  Timer? _debounce;

  /// Search text.
  final _search = TextEditingController();

  /// Scroll of the card list.
  final _scroll = ScrollController();

  /// True once the list left the top: the header gets its shadow.
  bool _scrolled = false;

  /// True after one and a half screens: the "back to top" button appears.
  bool _far = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Tracks the two scroll thresholds, redrawing only when one flips.
  void _onScroll() {
    final offset = _scroll.hasClients ? _scroll.offset : 0.0;
    final scrolled = offset > 2;
    final far = offset > 600.h;
    if (scrolled != _scrolled || far != _far) {
      setState(() {
        _scrolled = scrolled;
        _far = far;
      });
    }
  }

  /// Applies the typed text after a short pause.
  void _onSearch(TasksBloc bloc, String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => bloc.add(TasksQueryChanged(bloc.state.query.copyWith(search: value.trim()))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TasksBloc, TasksState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<TasksBloc>();
        final query = state.query;
        // True until the first page arrives: skeleton cards under the search row.
        final loading = state.items.isEmpty && (state.status.isLoading || state.status == ScreenStatus.initial);
        final searchRow = Row(
          children: [
            Expanded(
              child: AdminSearchField(controller: _search, onChanged: (v) => _onSearch(bloc, v)),
            ),
            8.w.width,
            StatusFilterButton(
              selected: TaskGroup.of(query.statuses),
              onSelected: (g) => bloc.add(TasksQueryChanged(query.copyWith(statuses: g.statuses))),
            ),
          ],
        );
        final emptyList = state.items.isEmpty && !loading && !state.status.isError;
        return Stack(
          children: [
            Column(
              children: [
                AdminHomeHeader(elevated: _scrolled),
                Expanded(
                  child: loading
                      ? Column(
                          children: [
                            Padding(padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 10.h), child: searchRow),
                            const Expanded(child: AdminTaskSkeleton()),
                          ],
                        )
                      : emptyList
                      // An empty list stands still: no scroll, bounce or pull-to-refresh.
                      ? Column(
                          children: [
                            Padding(padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0), child: searchRow),
                            Padding(
                              padding: EdgeInsets.fromLTRB(40.w, 64.h, 40.w, 0),
                              child: query.search.isNotEmpty
                                  ? Column(
                                      children: [
                                        Text(
                                          TrWords.admSearchNoneT.tr(),
                                          textAlign: TextAlign.center,
                                          style: theme.textStyle.copyWith(
                                            fontSize: 15.sp,
                                            height: 20 / 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        6.h.height,
                                        Text(
                                          TrWords.admSearchNoneD2.tr(),
                                          textAlign: TextAlign.center,
                                          style: theme.textStyle.copyWith(
                                            fontSize: 13.sp,
                                            height: 18 / 13,
                                            fontWeight: FontWeight.w400,
                                            color: theme.grayText,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        Text(
                                          TrWords.admListEmptyT.tr(),
                                          textAlign: TextAlign.center,
                                          style: theme.textStyle.copyWith(
                                            fontSize: 15.sp,
                                            height: 20 / 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        6.h.height,
                                        Text(
                                          TrWords.admListEmptyD.tr(),
                                          textAlign: TextAlign.center,
                                          style: theme.textStyle.copyWith(
                                            fontSize: 13.sp,
                                            height: 18 / 13,
                                            fontWeight: FontWeight.w400,
                                            color: theme.grayText,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        )
                      : RefreshList(
                          controller: _scroll,
                          exactPadding: true,
                          gap: 10,
                          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 120.h),
                          onRefresh: () async {
                            bloc.add(const TasksRefreshed());
                            await bloc.stream.firstWhere((s) => !s.refreshing);
                          },
                          onLoadMore: () => bloc.add(const TasksMoreRequested()),
                          isLoadingMore: state.isLoadingMore,
                          children: [
                            searchRow,
                            if (state.status.isError && state.items.isEmpty)
                              ErrorState.of(null, onRetry: () => bloc.add(const TasksStarted())),
                            for (final task in state.items)
                              AdminTaskCard(
                                key: ValueKey(task.id),
                                task: task,
                                onTap: () => context.push(Routes.taskDetail.of(task.id)),
                              ),
                          ],
                        ),
                ),
              ],
            ),
            if (_far)
              Positioned(
                right: 27.w,
                bottom: 30.h + MediaQuery.of(context).padding.bottom.clamp(14.h, 60.h) + 58.w,
                child: Semantics(
                  button: true,
                  label: TrWords.admToTop.tr(),
                  child: GestureDetector(
                    onTap: () =>
                        _scroll.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic),
                    child: Container(
                      width: 44.w,
                      height: 44.w,
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: theme.line),
                        boxShadow: const [BoxShadow(offset: Offset(0, 6), blurRadius: 16, color: Color(0x1F0F2819))],
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(AppIcons.up, size: 22.sp, color: theme.text),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
