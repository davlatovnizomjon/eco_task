import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/log_kind.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/task_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/infrastructure/repository/tasks_repository.dart';
import 'package:eco_task/presentation/pages/admin/main/presentation/widgets/admin_bar.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/toast/toast.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/app_loader.dart';
import 'package:eco_task/presentation/public/widgets/task_card.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/utils/formatters/money_formatter.dart';

import '../bloc/bloc.dart';
import 'dialogs/address_sheet.dart';
import 'dialogs/cancel_sheet.dart';
import 'dialogs/task_menu.dart';
import 'widgets/cancel_reason_card.dart';
import 'widgets/client_card.dart';
import 'widgets/money_card.dart';
import 'widgets/no_staff_card.dart';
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

  /// Opens the three-dot menu: edit, share, cancel.
  void _menu(BuildContext context, TaskModel task) {
    TaskMenu.show(context, [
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

  /// The green button of the bottom row.
  Widget _main(TaskDetailState state, String text, VoidCallback onPressed) => PrimaryButton(
    text: text,
    height: 48.h,
    decoration: BoxDecoration(color: theme.primary, borderRadius: 14.circular),
    isLoading: state.busy,
    onPressed: state.busy ? null : onPressed,
  );

  /// Bottom row of an open task: the chat button, then the next step — confirm a client's order, assign workers, send
  /// them to work, or close the work as done / not done.
  Widget _actions(BuildContext context, TaskDetailState state, TaskModel task) {
    final bloc = context.read<TaskDetailBloc>();
    // A client's new order has one step: confirm it. No chat and nobody to assign until then.
    if (task.status == TaskStatus.rev) {
      return _main(state, TrWords.admApprove.tr(), () => bloc.add(const TaskDetailApproved()));
    }
    return Row(
      children: [
        Semantics(
          button: true,
          label: TrWords.admNavChat.tr(),
          child: Material(
            color: theme.cardColor,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: 14.circular,
              side: BorderSide(color: theme.line),
            ),
            child: InkWell(
              onTap: () => context.push(Routes.taskChat.of(task.id)),
              child: SizedBox(
                width: 52.w,
                height: 48.h,
                child: Center(
                  child: AppIcon(AppIcons.bubble, size: 22.sp, color: theme.text),
                ),
              ),
            ),
          ),
        ),
        10.w.width,
        if (task.status == TaskStatus.prog) ...[
          Expanded(
            // The board's two buttons share the row 121 : 165.
            flex: 121,
            child: PrimaryButton(
              text: TrWords.admNotDone.tr(),
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: 14.circular,
                border: Border.all(color: Color.lerp(theme.line, theme.red, 0.35)!),
              ),
              textStyle: theme.textStyle.copyWith(fontWeight: FontWeight.w600, color: theme.red),
              onPressed: state.busy ? null : () => CancelSheet.show(context, task.code, failed: true),
            ),
          ),
          10.w.width,
          Expanded(
            flex: 165,
            child: _main(state, TrWords.admMarkDone.tr(), () => bloc.add(const TaskDetailCompleted())),
          ),
        ] else
          Expanded(
            child: task.assignees.isEmpty
                ? _main(state, TrWords.admAssign.tr(), () => _edit(context, task, pickStaff: true))
                : _main(state, TrWords.admStartWork.tr(), () => bloc.add(const TaskDetailStartedWork())),
          ),
      ],
    );
  }

  /// Cards of the page, top to bottom.
  List<Widget> _cards(BuildContext context, TaskModel task, {required bool open}) {
    final dropped = task.status == TaskStatus.canc || task.status == TaskStatus.fail;
    final done = task.status == TaskStatus.done;
    return [
      TaskHeadCard(task: task),
      TaskFactsCard(task: task, onAddress: () => AddressSheet.show(context, task)),
      if (task.clientPaid != null && done) MoneyCard(task: task),
      if (task.client.isNotEmpty && !done) ClientCard(task: task),
      if (dropped && task.cancelReason.isNotEmpty)
        CancelReasonCard(
          reason: task.cancelReason,
          at: task.log.where((l) => l.kind == LogKind.canceled || l.kind == LogKind.failed).firstOrNull?.at.toLocal(),
        ),
      if (!dropped && task.status != TaskStatus.rev)
        if (task.assignees.isNotEmpty)
          TeamCard(people: task.assignees)
        else if (open)
          NoStaffCard(onTap: () => _edit(context, task, pickStaff: true)),
    ];
  }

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
        // 34 above the screen edge on iOS, as on the board; elsewhere the system navigation bar is added.
        final bottom =
            34.h + (Theme.of(context).platform == TargetPlatform.iOS ? 0 : MediaQuery.of(context).padding.bottom);
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              AdminBar(
                title: task?.code ?? '',
                leading: AdminBarAction(
                  icon: AppIcons.left,
                  label: MaterialLocalizations.of(context).backButtonTooltip,
                  onTap: () => context.pop(),
                ),
                actions: [
                  if (open)
                    AdminBarAction(
                      icon: AppIcons.dotsThin,
                      label: TrWords.coMenuA11yOrder.tr(),
                      onTap: () => _menu(context, task),
                    ),
                ],
              ),
              Expanded(
                child: task == null
                    ? (state.status.isError
                          ? ErrorState.of(state.failure, onRetry: () => bloc.add(const TaskDetailStarted()))
                          : const Center(child: AppLoader()))
                    // No pull-to-refresh: the page loads on opening and after every change.
                    : Stack(
                        children: [
                          SingleChildScrollView(
                            // Without `primary` a page that fits the screen does not move at all.
                            primary: false,
                            // The cards pass under the buttons, which lie on the page itself.
                            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, bottom + (open ? 76.h : 0)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 10.h,
                              children: _cards(context, task, open: open),
                            ),
                          ),
                          if (open)
                            Positioned(left: 16.w, right: 16.w, bottom: bottom, child: _actions(context, state, task)),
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
