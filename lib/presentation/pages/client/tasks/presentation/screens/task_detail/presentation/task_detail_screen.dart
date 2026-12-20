import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/log_kind.dart';
import 'package:eco_task/domain/common/enums/task_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/infrastructure/repository/tasks_repository.dart';
import 'package:eco_task/presentation/public/dialogs/action_menu.dart';
import 'package:eco_task/presentation/public/toast/toast.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/widgets/app_loader.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/task_card.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/utils/formatters/money_formatter.dart';

import '../bloc/bloc.dart';
import 'dialogs/address_sheet.dart';
import 'dialogs/cancel_sheet.dart';
import 'widgets/cancel_reason_card.dart';
import 'widgets/order_facts_card.dart';
import 'widgets/order_head_card.dart';
import 'widgets/responsible_card.dart';

/// One order of the client: the title card with photos, the facts (status, address, price, date), the cancel reason of a
/// canceled order, the responsible people and — while someone works on it — the "Chat" button. The "⋯" menu shares
/// the order; a new order can also be edited or canceled. Provides [TaskDetailBloc].
class TaskDetailScreen extends StatelessWidget {
  /// Id of the order to show.
  final String taskId;

  /// Builds the screen.
  const TaskDetailScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          TaskDetailBloc(repository: RepositoryProvider.of<TasksRepository>(ctx), taskId: taskId)
            ..add(const TaskDetailStarted()),
      child: const _TaskDetailView(),
    );
  }
}

/// Renders the order and wires its actions.
class _TaskDetailView extends StatelessWidget {
  /// Builds the view.
  const _TaskDetailView();

  /// Copies a short summary of [task] to the clipboard and says so in a toast.
  Future<void> _share(BuildContext context, TaskModel task) async {
    final lines = [
      '${task.code} · ${task.title}',
      if (task.address.isNotEmpty) task.address,
      TaskCard.whenOf(task),
      if (task.reward > 0) MoneyFormatter.amount(task.reward, task.currency),
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (!context.mounted) return;
    showToast(context, '${TrWords.coCopied.tr()}: ${task.code}', kind: ToastKind.success);
  }

  /// Opens the "⋯" menu: share always; edit and cancel while the order is still new.
  void _menu(BuildContext context, TaskModel task) {
    /// Bloc of this screen, captured before the menu's own route is pushed.
    final bloc = context.read<TaskDetailBloc>();
    ActionMenu.show(context, [
      (icon: AppIcons.share, label: TrWords.coShare.tr(), danger: false, onTap: () => _share(context, task)),
      // Still the client's to change: waiting for confirmation, or not taken yet.
      if (task.status == TaskStatus.rev || task.status == TaskStatus.fresh) ...[
        (
          icon: AppIcons.edit,
          label: TrWords.coEdit.tr(),
          danger: false,
          onTap: () async {
            await context.push(Routes.taskEdit.of(task.id));
            bloc.add(const TaskDetailRefreshed());
          },
        ),
        (
          icon: AppIcons.ban,
          label: TrWords.coCancelOrder.tr(),
          danger: true,
          onTap: () => CancelSheet.show(context, task.code),
        ),
      ],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskDetailBloc, TaskDetailState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<TaskDetailBloc>();
        final task = state.task;
        // The chat exists only while the order is being worked on.
        final chat = task != null && task.status == TaskStatus.prog;
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(
                title: task?.code ?? '',
                actions: [
                  if (task != null)
                    Semantics(
                      button: true,
                      label: TrWords.coMenuA11yOrder.tr(),
                      child: HeaderAction(icon: AppIcons.dotsV, color: theme.text, onTap: () => _menu(context, task)),
                    ),
                ],
              ),
              Expanded(
                child: task == null
                    ? (state.status.isError
                          ? ErrorState.of(state.failure, onRetry: () => bloc.add(const TaskDetailStarted()))
                          : const Center(child: AppLoader()))
                    // No pull-to-refresh here: the page loads on opening and after the order is edited or canceled.
                    : ListView(
                        // Without `primary` a page that fits the screen does not move at all.
                        primary: false,
                        padding: EdgeInsets.fromLTRB(
                          16.w,
                          12.h,
                          16.w,
                          chat ? 12.h : 24.h + MediaQuery.of(context).padding.bottom,
                        ),
                        children: [
                          OrderHeadCard(task: task),
                          14.h.height,
                          OrderFactsCard(task: task, onAddress: () => AddressSheet.show(context, task)),
                          if (task.status == TaskStatus.canc && task.cancelReason.isNotEmpty) ...[
                            14.h.height,
                            CancelReasonCard(
                              reason: task.cancelReason,
                              at: task.log.where((l) => l.kind == LogKind.canceled).firstOrNull?.at,
                            ),
                          ],
                          // While the order waits for confirmation nobody is responsible for it yet.
                          if (task.assignees.isNotEmpty &&
                              task.status != TaskStatus.canc &&
                              task.status != TaskStatus.rev) ...[
                            14.h.height,
                            ResponsibleCard(people: task.assignees),
                          ],
                        ],
                      ),
              ),
              if (chat)
                Padding(
                  // 34 above the screen edge on iOS; elsewhere the system navigation bar is added.
                  padding: EdgeInsets.fromLTRB(
                    16.w,
                    0,
                    16.w,
                    34.h +
                        (Theme.of(context).platform == TargetPlatform.iOS ? 0 : MediaQuery.of(context).padding.bottom),
                  ),
                  child: PrimaryButton(
                    text: TrWords.coChat.tr(),
                    icon: AppIcons.msg,
                    height: 52.h,
                    onPressed: () => context.push(Routes.taskChat.of(task.id)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
