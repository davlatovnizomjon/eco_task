import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/task_status.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';
import 'package:eco_task/utils/formatters/money_formatter.dart';

/// The admin list's wording and color of a [TaskStatus] (board 1.3): a client order waiting for confirmation is
/// "Kutilmoqda" (amber), a new task "Ochiq" (gray), "Bajarilmoqda" (blue), "Bajarildi" (green) and both a failed and a
/// canceled task "Bekor qilindi" (red).
class AdminStatus {
  /// Static namespace; never instantiated.
  const AdminStatus._();

  /// Name of [status] in the admin list.
  static String label(TaskStatus status) => switch (status) {
    TaskStatus.rev => TrWords.admStWait.tr(),
    TaskStatus.fresh => TrWords.admStOpen.tr(),
    TaskStatus.prog => TrWords.admStProg.tr(),
    TaskStatus.done => TrWords.stDone.tr(),
    TaskStatus.fail || TaskStatus.canc => TrWords.stCanc.tr(),
  };

  /// Color of [status]: the card's left edge, its dot and the filter dots.
  static Color color(TaskStatus status) => switch (status) {
    TaskStatus.rev => theme.warn,
    TaskStatus.fresh => theme.neutral,
    TaskStatus.prog => theme.info,
    TaskStatus.done => theme.primary,
    TaskStatus.fail || TaskStatus.canc => theme.red,
  };
}

/// One task in the admin's list (design `.tcard`): a 4 px status-colored left edge, the code with the status dot and
/// name, the title, then four rows with a glyph — address, date and time, who does it and the price. A missing value is
/// written in the gray placeholder ("Manzil ko‘rsatilmagan", "Vaqt belgilanmagan", "Biriktirilmagan", "Kelishilmagan").
class AdminTaskCard extends StatelessWidget {
  /// Task drawn by the card.
  final TaskModel task;

  /// Tap handler.
  final VoidCallback onTap;

  /// Builds the card.
  const AdminTaskCard({super.key, required this.task, required this.onTap});

  /// Who does [task]: `Murod Y.` and `+2` for more people; empty while nobody is assigned.
  static String _who(TaskModel task) {
    if (task.assignees.isEmpty) return '';
    final parts = task.assignees.first.user.name.trim().split(RegExp(r'\s+'));
    final short = parts.length > 1 ? '${parts.first} ${parts[1][0]}.' : parts.first;
    return task.assignees.length > 1 ? '$short +${task.assignees.length - 1}' : short;
  }

  @override
  Widget build(BuildContext context) {
    final color = AdminStatus.color(task.status);
    final money = task.reward > 0 ? MoneyFormatter.amount(task.reward, task.currency) : '';
    return Material(
      color: theme.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: 18.circular,
        side: BorderSide(color: theme.line),
      ),
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4.w, color: color),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task.code,
                              style: theme.textStyle.copyWith(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.36,
                                color: theme.grayText,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                          Container(
                            width: 7.w,
                            height: 7.w,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          6.w.width,
                          Text(
                            AdminStatus.label(task.status),
                            style: theme.textStyle.copyWith(
                              fontSize: 12.sp,
                              height: 16 / 12,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                      4.h.height,
                      Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textStyle.copyWith(
                          fontSize: 16.sp,
                          height: 21 / 16,
                          fontWeight: FontWeight.w600,
                          fontVariations: const [FontVariation('wght', 650)],
                        ),
                      ),
                      6.h.height,
                      _Row(icon: AppIcons.pin, text: task.address, empty: TrWords.admNoAddr.tr()),
                      2.h.height,
                      _Row(
                        icon: AppIcons.cal,
                        text: task.hasTime
                            ? '${DateFormatter.day(task.due)} ${task.due.year}, ${DateFormatter.time(task.due)}'
                            : '',
                        empty: TrWords.admNoTime.tr(),
                      ),
                      2.h.height,
                      _Row(icon: AppIcons.user, text: _who(task), empty: TrWords.admUnassigned.tr()),
                      if (!task.priceHidden) ...[
                        2.h.height,
                        _Row(icon: AppIcons.wallet, text: money, empty: TrWords.admNoPrice.tr(), bold: true),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One glyph-and-text row of the card; [empty] is written in the gray placeholder color when [text] is blank.
class _Row extends StatelessWidget {
  /// Glyph asset.
  final String icon;

  /// The value; blank when it is not set.
  final String text;

  /// Placeholder shown when [text] is blank.
  final String empty;

  /// True for the price: the value is bold and in the text color.
  final bool bold;

  /// Builds the row.
  const _Row({required this.icon, required this.text, required this.empty, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final blank = text.isEmpty;
    return Row(
      children: [
        AppIcon(icon, size: 16.sp, color: theme.grayText),
        8.w.width,
        Expanded(
          child: Text(
            blank ? empty : text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textStyle.copyWith(
              fontSize: 13.sp,
              height: 18 / 13,
              fontWeight: bold && !blank ? FontWeight.w700 : FontWeight.w400,
              color: blank ? theme.grayText : (bold ? theme.text : theme.textSecondary),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
