import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';
import 'package:eco_task/presentation/public/widgets/detail_row.dart';
import 'package:eco_task/presentation/public/widgets/status_chip.dart';
import 'package:eco_task/presentation/public/widgets/task_card.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';
import 'package:eco_task/utils/formatters/money_formatter.dart';

/// Facts card of the task page: the status pill, the address (a tap opens the address sheet), the price and the date
/// the task was placed. Rows without data are hidden.
class TaskFactsCard extends StatelessWidget {
  /// Order shown.
  final TaskModel task;

  /// Opens the address sheet.
  final VoidCallback onAddress;

  /// Builds the card.
  const TaskFactsCard({super.key, required this.task, required this.onAddress});

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      decoration: theme.panelDecor.copyWith(borderRadius: 18.circular),
      child: Column(
        children: [
          DetailRow(
            first: true,
            icon: AppIcons.tasks,
            label: TrWords.coStatus.tr(),
            trailing: StatusChip(label: task.status.title, tone: TaskCard.toneOf(task.status), icon: task.status.icon),
          ),
          if (task.address.isNotEmpty)
            DetailRow(
              icon: AppIcons.pin,
              label: TrWords.coAddress.tr(),
              value: task.address,
              bold: true,
              onTap: onAddress,
            ),
          DetailRow(
            icon: AppIcons.wallet,
            label: TrWords.coPrice.tr(),
            value: task.reward > 0 ? MoneyFormatter.amount(task.reward, task.currency) : TrWords.admNoPrice.tr(),
            bold: true,
          ),
          DetailRow(icon: AppIcons.cal, label: TrWords.coDate.tr(), value: DateFormatter.dayTime(task.due), bold: true),
        ],
      ),
    );
  }
}
