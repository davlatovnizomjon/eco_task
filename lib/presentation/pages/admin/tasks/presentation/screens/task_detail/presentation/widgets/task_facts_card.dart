import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/task_status.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';
import 'package:eco_task/utils/formatters/money_formatter.dart';

import 'detail_card.dart';
import 'fact_row.dart';

/// Address (opens its sheet), agreed time, creation time and price of a task. A missing value is written in gray; the
/// price of a canceled or failed task is crossed out.
class TaskFactsCard extends StatelessWidget {
  /// Task drawn by the card.
  final TaskModel task;

  /// Opens the address sheet.
  final VoidCallback onAddress;

  /// Builds the card.
  const TaskFactsCard({super.key, required this.task, required this.onAddress});

  /// Agreed time of [task]; only the day when no hour was chosen, empty when there is no date at all (the API model then
  /// carries the creation moment, which is not a midnight).
  static String _when(TaskModel task) {
    if (task.hasTime) return DateFormatter.full(task.due);
    final dayOnly = task.due.hour == 0 && task.due.minute == 0 && task.due.second == 0;
    return dayOnly ? '${DateFormatter.day(task.due)} ${task.due.year}' : '';
  }

  @override
  Widget build(BuildContext context) {
    final dropped = task.status == TaskStatus.canc || task.status == TaskStatus.fail;
    final when = _when(task);
    final priced = task.reward > 0;
    final created = task.createdAt;
    return DetailCard(
      child: Column(
        children: [
          FactRow(
            first: true,
            icon: AppIcons.pin,
            label: TrWords.coAddress.tr(),
            value: task.address.isEmpty ? TrWords.admNoAddr.tr() : task.address,
            color: task.address.isEmpty ? theme.grayText : null,
            weight: task.address.isEmpty ? FontWeight.w500 : FontWeight.w600,
            onTap: task.address.isEmpty ? null : onAddress,
          ),
          FactRow(
            icon: AppIcons.cal,
            label: TrWords.admSched.tr(),
            value: when.isEmpty ? TrWords.admNoTime.tr() : when,
            color: when.isEmpty ? theme.grayText : null,
            weight: when.isEmpty ? FontWeight.w500 : FontWeight.w600,
          ),
          if (created != null)
            FactRow(
              icon: AppIcons.clock,
              label: TrWords.admCreatedAt.tr(),
              value: DateFormatter.full(created),
              color: theme.textSecondary,
              weight: FontWeight.w500,
            ),
          if (!task.priceHidden)
            FactRow(
              icon: AppIcons.wallet,
              label: TrWords.coPrice.tr(),
              value: priced ? MoneyFormatter.amount(task.reward, task.currency) : TrWords.admNoPrice.tr(),
              color: priced && !dropped ? null : theme.grayText,
              weight: priced && !dropped ? FontWeight.w600 : FontWeight.w500,
              struck: priced && dropped,
            ),
        ],
      ),
    );
  }
}
