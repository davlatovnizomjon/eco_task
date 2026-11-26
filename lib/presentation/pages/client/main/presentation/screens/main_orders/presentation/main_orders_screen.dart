import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/tasks_repository.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/public/widgets/task_card.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import '../bloc/bloc.dart';
import 'widgets/main_empty_state.dart';

/// The active orders (new, in progress, in review) on the client's home page, without a header. The "Buyurtma berish"
/// button sits under the cards; with no orders it moves into the empty state, and while loading or after a failed load
/// it is hidden. Provides [MainOrdersBloc] over the app-wide [TasksRepository].
class MainOrdersScreen extends StatelessWidget {
  /// Reloads the whole home page when the "Internet yo‘q" dialog confirms the connection is back.
  final VoidCallback onRetry;

  /// Builds the list.
  const MainOrdersScreen({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          MainOrdersBloc(repository: RepositoryProvider.of<TasksRepository>(ctx))..add(const MainOrdersStarted()),
      child: _MainOrdersView(onRetry: onRetry),
    );
  }
}

/// Renders the skeleton, the error or empty state, or the cards, with pull-to-refresh and paging.
class _MainOrdersView extends StatelessWidget {
  /// Reloads the whole home page after the connection is back.
  final VoidCallback onRetry;

  /// Builds the view.
  const _MainOrdersView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MainOrdersBloc, MainOrdersState>(
      listenWhen: (prev, cur) => cur.response != null,
      // A dialog only for "no internet"; every other failure is shown by the error state (or ignored when data is on screen).
      listener: (context, state) {
        if (isNoInternet(state.response)) showScreenResponse(context, state.response!, onRetry: onRetry);
      },
      builder: (context, state) {
        final bloc = context.read<MainOrdersBloc>();
        // The very first frame (before the load starts) already shows the skeleton, never a flash of the empty state.
        if (state.status.isLoading || state.status == ScreenStatus.initial) return const TaskCardSkeleton();
        final failed = state.status.isError;
        final list = RefreshList(
          // RefreshList adds 8 above the first card: 4 + 8 = the 12 between the app bar and the list.
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
          onRefresh: () async {
            bloc.add(const MainOrdersRefreshed());
            await bloc.stream.firstWhere((s) => !s.refreshing);
          },
          onLoadMore: () => bloc.add(const MainOrdersMoreRequested()),
          isLoadingMore: state.isLoadingMore,
          isError: failed,
          errorPlaceholder: ErrorState.of(state.failure, onRetry: () => bloc.add(const MainOrdersStarted())),
          emptyPlaceholder: MainEmptyState(onOrder: () => context.push(Routes.taskNew.path)),
          children: state.items
              .map(
                (task) => TaskCard(
                  key: ValueKey(task.id),
                  task: task,
                  onTap: () => context.push(Routes.taskDetail.of(task.id)),
                ),
              )
              .toList(growable: false),
        );
        // No orders (or a failed load): the list alone; its empty state carries its own button.
        if (state.items.isEmpty) return list;
        // The order button sits under the list, always visible.
        return Column(
          children: [
            Expanded(child: list),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, MediaQuery.of(context).padding.bottom + 16.h),
              child: PrimaryButton(
                text: TrWords.coOrderBtn.tr(),
                icon: AppIcons.plus,
                height: 52.h,
                onPressed: () => context.push(Routes.taskNew.path),
              ),
            ),
          ],
        );
      },
    );
  }
}
