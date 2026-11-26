import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/tasks_repository.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/public/widgets/task_card.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import '../bloc/bloc.dart';

/// "Arxiv": the client's closed orders (done, failed, canceled), newest first, under a back bar. Shows the skeleton
/// while loading, the error or the empty state, or the order cards with pull-to-refresh and paging. Provides
/// [ArchiveBloc] over the app-wide [TasksRepository].
class ArchiveScreen extends StatelessWidget {
  /// Builds the screen.
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          ArchiveBloc(repository: RepositoryProvider.of<TasksRepository>(ctx))..add(const ArchiveStarted()),
      child: const _ArchiveView(),
    );
  }
}

/// Renders the bar and the list for the current [ArchiveState].
class _ArchiveView extends StatelessWidget {
  /// Builds the view.
  const _ArchiveView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ArchiveBloc, ArchiveState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<ArchiveBloc>();
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(title: TrWords.coMenuArchive.tr()),
              Expanded(
                // The very first frame (before the load starts) already shows the skeleton.
                child: state.status.isLoading || state.status == ScreenStatus.initial
                    ? const TaskCardSkeleton()
                    : RefreshList(
                        // RefreshList adds 8 above the first card: 4 + 8 = the 12 between the app bar and the list.
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
                        onRefresh: () async {
                          bloc.add(const ArchiveRefreshed());
                          await bloc.stream.firstWhere((s) => !s.refreshing);
                        },
                        onLoadMore: () => bloc.add(const ArchiveMoreRequested()),
                        isLoadingMore: state.isLoadingMore,
                        isError: state.status.isError,
 errorPlaceholder: ErrorState.of(state.failure, onRetry: () => bloc.add(const ArchiveStarted())),
 emptyPlaceholder: EmptyView(
                                icon: AppIcons.tasks,
                                title: TrWords.coArchEmptyT.tr(),
                                message: TrWords.coArchEmptyD.tr(),
                              ),
                        children: [
                          for (final task in state.items)
                            TaskCard(task: task, onTap: () => context.push(Routes.taskDetail.of(task.id))),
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
