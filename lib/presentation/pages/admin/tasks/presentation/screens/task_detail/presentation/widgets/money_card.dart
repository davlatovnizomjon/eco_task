import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/utils/formatters/money_formatter.dart';

import 'detail_card.dart';
import 'fact_row.dart';

/// "Hisob-kitob" of a finished task: the agreed price, what the client paid, the expense and the profit (paid − expense),
/// which is red when negative.
class MoneyCard extends StatelessWidget {
  /// Finished task with its figures.
  final TaskModel task;

  /// Builds the card.
  const MoneyCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final currency = task.finishCurrency.isEmpty ? task.currency : task.finishCurrency;
    final paid = task.clientPaid ?? 0;
    final expense = task.expense ?? 0;
    final profit = paid - expense;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Text(
            TrWords.admAccount.tr(),
            style: theme.fieldLabel.copyWith(fontSize: 12.sp, height: 15 / 12, color: theme.grayText),
          ),
        ),
        6.h.height,
        DetailCard(
          child: Column(
            children: [
              FactRow(
                first: true,
                label: TrWords.admAgreed.tr(),
                value: task.reward > 0 ? MoneyFormatter.amount(task.reward, task.currency) : TrWords.admNoPrice.tr(),
              ),
              FactRow(label: TrWords.admPaid.tr(), value: MoneyFormatter.amount(paid, currency)),
              FactRow(label: TrWords.admExpense.tr(), value: MoneyFormatter.amount(expense, currency)),
              FactRow(
                label: TrWords.admProfit.tr(),
                value: MoneyFormatter.amount(profit, currency),
                color: profit < 0 ? theme.red : theme.primary,
                weight: FontWeight.w700,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
