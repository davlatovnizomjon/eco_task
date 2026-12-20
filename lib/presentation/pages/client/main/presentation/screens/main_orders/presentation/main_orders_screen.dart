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
import 'package:eco_task/presentation/public/widgets/round_empty_state.dart';
import 'package:eco_task/presentation/public/widgets/task_card.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import '../bloc/bloc.dart';

/// The active orders (new, in progress, in review) on the client's home page, without a header. There is no bottom
/// button (the header "+" places an order); only the empty state has its own "Buyurtma berish". Provides
/// [MainOrdersBloc] over the app-wide [TasksRepository].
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
        if (state.status.isLoading || state.status == ScreenStatus.initial) return const TaskCardSkeleton(count: 3);
        final failed = state.status.isError;
        return RefreshList(
          // 12 under the app bar and between the cards, 24 under the last one (iOS: from the screen edge; elsewhere the
          // system navigation bar is added, or it would cover the card).
          exactPadding: true,
          padding: EdgeInsets.fromLTRB(
            16.w,
            12.h,
            16.w,
            24.h + (Theme.of(context).platform == TargetPlatform.iOS ? 0 : MediaQuery.of(context).viewPadding.bottom),
          ),
          gap: 12,
          onRefresh: () async {
            bloc.add(const MainOrdersRefreshed());
            await bloc.stream.firstWhere((s) => !s.refreshing);
          },
          onLoadMore: () => bloc.add(const MainOrdersMoreRequested()),
          isLoadingMore: state.isLoadingMore,
          isError: failed,
          errorPlaceholder: ErrorState.of(state.failure, onRetry: () => bloc.add(const MainOrdersStarted())),
          emptyPlaceholder: RoundEmptyState(
            icon: AppIcons.tasks,
            title: TrWords.coEmptyT.tr(),
            message: TrWords.coEmptyD2.tr(),
            // PrimaryButton fills the width it is offered; IntrinsicWidth makes it hug its label like the design.
            action: IntrinsicWidth(
              child: PrimaryButton(
                text: TrWords.coOrderBtn.tr(),
                icon: AppIcons.plus,
                height: 52.h,
                padding: EdgeInsets.symmetric(horizontal: 22.w),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: 14.circular,
                  border: Border.all(color: theme.line),
                ),
                textStyle: theme.textStyle.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w600, color: theme.text),
                onPressed: () async {
                  await context.push(Routes.taskNew.path);
                  // No pull-to-refresh on the empty list: reload so that a new order appears.
                  if (!bloc.isClosed) bloc.add(const MainOrdersRefreshed());
                },
              ),
            ),
          ),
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
      },
    );
  }
}
