import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/log_kind.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/domain/common/enums/task_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/infrastructure/repository/tasks_repository.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/dialogs/action_menu.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/toast/toast.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/app_loader.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/task_card.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/utils/formatters/money_formatter.dart';

import '../bloc/bloc.dart';
import 'dialogs/address_sheet.dart';
import 'dialogs/cancel_sheet.dart';
import 'widgets/cancel_reason_card.dart';
import 'widgets/client_card.dart';
import 'widgets/money_card.dart';
import 'widgets/task_facts_card.dart';
import 'widgets/task_head_card.dart';
import 'widgets/team_card.dart';

/// Admin's task details: head, facts, the finishing figures, the client, the cancel reason and the team, with the
/// chat and edit/assign/approve buttons for open tasks. Provides [TaskDetailBloc].
class TaskDetailScreen extends StatelessWidget {
  /// Id of the task to show.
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

/// Renders the task and wires its actions.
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

  /// Opens the edit form (with the staff sheet already open when [pickStaff]) and reloads afterwards.
  Future<void> _edit(BuildContext context, TaskModel task, {bool pickStaff = false}) async {
    final bloc = context.read<TaskDetailBloc>();
    await context.push('${Routes.taskEdit.of(task.id)}${pickStaff ? '?pick=staff' : ''}');
    bloc.add(const TaskDetailRefreshed());
  }

  /// The "⋯" menu of an open task: edit, share, cancel.
  void _menu(BuildContext context, TaskModel task) {
    ActionMenu.show(context, [
      (icon: AppIcons.edit, label: TrWords.coEdit.tr(), danger: false, onTap: () => _edit(context, task)),
      (icon: AppIcons.share, label: TrWords.coShare.tr(), danger: false, onTap: () => _share(context, task)),
      (
        icon: AppIcons.ban,
        label: TrWords.admCancelTask.tr(),
        danger: true,
        onTap: () => CancelSheet.show(context, task.code),
      ),
    ]);
  }

  /// Chat square and the main action of an open task.
  Widget _actions(BuildContext context, TaskDetailState state, TaskModel task) {
    final unassigned = task.assignees.isEmpty;
    final review = task.status == TaskStatus.rev;
    // A client's new order has one step: confirm it. No chat and nobody to assign until then.
    if (review) {
      return PrimaryButton(
        text: TrWords.admApprove.tr(),
        icon: AppIcons.checkc,
        height: 52.h,
        isLoading: state.busy,
        onPressed: state.busy ? null : () => context.read<TaskDetailBloc>().add(const TaskDetailApproved()),
      );
    }
    return Row(
      children: [
        SizedBox(
          width: 56.w,
          child: PrimaryButton.unActive(
            text: '',
            icon: AppIcons.msg,
            height: 52.h,
            onPressed: () => context.push(Routes.taskChat.of(task.id)),
          ),
        ),
        10.w.width,
        Expanded(
          child: unassigned
              ? PrimaryButton(
                  text: TrWords.admAssign.tr(),
                  icon: AppIcons.user,
                  height: 52.h,
                  onPressed: () => _edit(context, task, pickStaff: true),
                )
              : PrimaryButton.unActive(
                  text: TrWords.coEdit.tr(),
                  icon: AppIcons.edit,
                  height: 52.h,
                  onPressed: () => _edit(context, task),
                ),
        ),
      ],
    );
  }

  /// The dashed "nobody is assigned yet" card; a tap assigns.
  Widget _noStaff(BuildContext context, TaskModel task) => CardWidget(
    onTap: () => _edit(context, task, pickStaff: true),
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
    decoration: theme.panelDecor.copyWith(borderRadius: 18.circular),
    child: Row(
      children: [
        AppIcon.tile(AppIcons.user, tone: StatusTone.warn, size: 36),
        12.w.width,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(TrWords.admNoStaff.tr(), style: theme.textStyle.copyWith(fontWeight: FontWeight.w600)),
              Text(TrWords.admNoStaffD.tr(), style: theme.cardSubtitle),
            ],
          ),
        ),
        AppIcon(AppIcons.right, size: 18.sp, color: theme.grayText),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskDetailBloc, TaskDetailState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<TaskDetailBloc>();
        final task = state.task;
        final open =
            task != null &&
            (task.status == TaskStatus.fresh || task.status == TaskStatus.prog || task.status == TaskStatus.rev);
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(
                title: task?.code ?? '',
                actions: [
                  if (open)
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
                    // No pull-to-refresh: the page loads on opening and after every edit, cancel or confirm.
                    : ListView(
                        // Without `primary` a page that fits the screen does not move at all.
                        primary: false,
                        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
                        children: [
                          TaskHeadCard(task: task),
                          14.h.height,
                          TaskFactsCard(task: task, onAddress: () => AddressSheet.show(context, task)),
                          if (task.clientPaid != null && task.status != TaskStatus.canc) ...[
                            14.h.height,
                            MoneyCard(task: task),
                          ],
                          if (task.client.isNotEmpty) ...[14.h.height, ClientCard(task: task)],
                          if (task.status == TaskStatus.canc && task.cancelReason.isNotEmpty) ...[
                            14.h.height,
                            CancelReasonCard(
                              reason: task.cancelReason,
                              at: task.log.where((l) => l.kind == LogKind.canceled).firstOrNull?.at,
                            ),
                          ],
                          if (task.assignees.isNotEmpty &&
                              task.status != TaskStatus.canc &&
                              task.status != TaskStatus.rev) ...[
                            14.h.height,
                            TeamCard(people: task.assignees),
                          ],
                          if (task.assignees.isEmpty && open && task.status != TaskStatus.rev) ...[
                            14.h.height,
                            _noStaff(context, task),
                          ],
                        ],
                      ),
              ),
              if (open)
                Padding(
                  // 34 above the screen edge on iOS, as on the board; elsewhere the system navigation bar is added.
                  padding: EdgeInsets.fromLTRB(
                    16.w,
                    0,
                    16.w,
                    34.h +
                        (Theme.of(context).platform == TargetPlatform.iOS ? 0 : MediaQuery.of(context).padding.bottom),
                  ),
                  child: _actions(context, state, task),
                ),
            ],
          ),
        );
      },
    );
  }
}
