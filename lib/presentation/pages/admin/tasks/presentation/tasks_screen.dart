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
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/public/widgets/task_card.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import '../bloc/bloc.dart';
import 'widgets/status_filter_menu.dart';

/// Admin tasks tab: the status filter as the title, search and "new task" actions, and the task cards with
/// pull-to-refresh and paging. Provides [TasksBloc] over the app-wide [TasksRepository].
class TasksScreen extends StatelessWidget {
  /// Builds the tab.
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => TasksBloc(repository: RepositoryProvider.of<TasksRepository>(ctx))..add(const TasksStarted()),
      child: const _TasksView(),
    );
  }
}

/// Renders the header (title or search field) and the list.
class _TasksView extends StatefulWidget {
  /// Builds the view.
  const _TasksView();

  @override
  State<_TasksView> createState() => _TasksViewState();
}

/// Owns the search field and its debounce.
class _TasksViewState extends State<_TasksView> {
  /// Delays the search request until typing pauses.
  Timer? _debounce;

  /// Search text.
  final _search = TextEditingController();

  /// True while the header shows the search field.
  bool _searching = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Applies the typed text after a short pause.
  void _onSearch(TasksBloc bloc, String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => bloc.add(TasksQueryChanged(bloc.state.query.copyWith(search: value.trim()))),
    );
  }

  /// Leaves search mode and shows the whole list again.
  void _closeSearch(TasksBloc bloc) {
    _debounce?.cancel();
    _search.clear();
    setState(() => _searching = false);
    if (bloc.state.query.search.isNotEmpty) bloc.add(TasksQueryChanged(bloc.state.query.copyWith(search: '')));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TasksBloc, TasksState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<TasksBloc>();
        final query = state.query;
        // True until the first page arrives: the count and the cards shimmer.
        final loading = state.items.isEmpty && (state.status.isLoading || state.status == ScreenStatus.initial);
        return Column(
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(16.w, MediaQuery.of(context).padding.top + 8.h, 8.w, 8.h),
              decoration: BoxDecoration(
                color: theme.cardColor,
                border: Border(bottom: BorderSide(color: theme.line, width: 0.5)),
              ),
              child: _searching
                  ? Row(
                      children: [
                        HeaderAction(icon: AppIcons.left, onTap: () => _closeSearch(bloc)),
                        Expanded(
                          child: TextField(
                            controller: _search,
                            autofocus: true,
                            onChanged: (v) => _onSearch(bloc, v),
                            style: theme.textStyle.copyWith(fontSize: 16.sp),
                            cursorColor: theme.primary,
                            decoration: InputDecoration(
                              isDense: true,
                              filled: true,
                              fillColor: theme.cardColorLight,
                              hintText: TrWords.admSearchHint.tr(),
                              prefixIcon: Padding(
                                padding: 12.w.all,
                                child: AppIcon(AppIcons.search, size: 20.sp, color: theme.textSecondary),
                              ),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  _search.clear();
                                  _onSearch(bloc, '');
                                },
                                icon: AppIcon(AppIcons.x, size: 18.sp, color: theme.grayText),
                              ),
                              contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: 14.circular,
                                borderSide: BorderSide(color: theme.primary, width: 1.5),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: 14.circular,
                                borderSide: BorderSide(color: theme.primary, width: 1.5),
                              ),
                            ),
                          ),
                        ),
                        8.w.width,
                      ],
                    )
                  : Row(
                      children: [
                        StatusFilterMenu(
                          selected: TaskGroup.of(query.statuses),
                          total: loading ? null : state.total,
                          onSelected: (g) => bloc.add(TasksQueryChanged(query.copyWith(statuses: g.statuses))),
                        ),
                        const Spacer(),
                        HeaderAction(icon: AppIcons.search, onTap: () => setState(() => _searching = true)),
                        Semantics(
                          button: true,
                          label: TrWords.admAddA11y.tr(),
                          child: HeaderAction(icon: AppIcons.plus, onTap: () => context.push(Routes.taskNew.path)),
                        ),
                      ],
                    ),
            ),
            Expanded(
              child: loading
                  ? const TaskCardSkeleton()
                  : RefreshList(
                      padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 120.h),
                      onRefresh: () async {
                        bloc.add(const TasksRefreshed());
                        await bloc.stream.firstWhere((s) => !s.refreshing);
                      },
                      onLoadMore: () => bloc.add(const TasksMoreRequested()),
                      isLoadingMore: state.isLoadingMore,
                      isError: state.status.isError,
                      errorPlaceholder: ErrorState.of(null, onRetry: () => bloc.add(const TasksStarted())),
                      emptyPlaceholder: query.search.isNotEmpty
                          ? EmptyView.tile(
                              icon: AppIcons.search,
                              title: TrWords.admSearchNoneT.tr(),
                              message: TrWords.admSearchNoneD.tr(args: [query.search]),
                            )
                          : EmptyView.tile(
                              icon: AppIcons.tasks,
                              title: TrWords.admListEmptyT.tr(),
                              message: TrWords.admListEmptyD.tr(),
                            ),
                      children: [
                        for (final task in state.items)
                          TaskCard(
                            key: ValueKey(task.id),
                            task: task,
                            showAssignee: true,
                            onTap: () => context.push(Routes.taskDetail.of(task.id)),
                          ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}
