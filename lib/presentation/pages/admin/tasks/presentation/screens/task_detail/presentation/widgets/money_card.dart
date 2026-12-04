import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';
import 'package:eco_task/utils/formatters/money_formatter.dart';

/// "Hisob-kitob" of a finished task: the agreed price, what the client paid, the expense and the profit
/// (paid − expense). Draw it only when [TaskModel.clientPaid] is known.
class MoneyCard extends StatelessWidget {
  /// Finished task.
  final TaskModel task;

  /// Builds the card.
  const MoneyCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final currency = task.finishCurrency.isEmpty ? task.currency : task.finishCurrency;
    final paid = task.clientPaid ?? 0;
    final expense = task.expense ?? 0;
    final profit = paid - expense;

    /// One labelled amount.
    Widget row(String label, String value) => Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
      child: Row(
        children: [
          Expanded(
            child: Text(label.tr(), style: theme.cardSubtitle.copyWith(fontSize: 14.sp)),
          ),
          Text(value, style: theme.textStyle.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
    return CardWidget(
      padding: EdgeInsets.zero,
      decoration: theme.panelDecor.copyWith(borderRadius: 18.circular),
      child: ClipRRect(
        borderRadius: 18.circular,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
              child: Text(TrWords.admAccount.tr(), style: theme.textStyle.copyWith(fontWeight: FontWeight.w600)),
            ),
            row(
              TrWords.admAgreed,
              task.reward > 0 ? MoneyFormatter.amount(task.reward, task.currency) : TrWords.admNoPrice.tr(),
            ),
            Divider(height: 0.5, color: theme.line),
            row(TrWords.admPaid, MoneyFormatter.amount(paid, currency)),
            Divider(height: 0.5, color: theme.line),
            row(TrWords.admExpense, MoneyFormatter.amount(expense, currency)),
            Container(
              color: theme.primaryTint,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      TrWords.admProfit.tr(),
                      style: theme.textStyle.copyWith(fontWeight: FontWeight.w700, color: theme.primaryDark),
                    ),
                  ),
                  Text(
                    MoneyFormatter.amount(profit, currency),
                    style: theme.textStyle.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: profit < 0 ? theme.red : theme.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
