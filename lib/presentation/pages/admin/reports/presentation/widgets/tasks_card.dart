import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/report_overview.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/shimmer_box.dart';

import 'income_card.dart';

/// Second card of the report tab: "Vazifalar" with the total, a three-part bar (done, in progress, canceled), a tinted
/// tile per part with its share and count, and the "Bajarilmagan vazifalar narxi" row that opens the task list. A null
/// [overview] draws the figures as shimmers.
class TasksCard extends StatelessWidget {
  /// Numbers shown; null while loading.
  final ReportOverview? overview;

  /// Currency of the unfinished value.
  final String currency;

  /// Opens the task list.
  final VoidCallback onOpenTasks;

  /// Builds the card.
  const TasksCard({super.key, required this.overview, required this.currency, required this.onOpenTasks});

  @override
  Widget build(BuildContext context) {
    final o = overview;
    final parts = [
      (theme.primary, TrWords.rptDone.tr(), o?.done),
      (theme.info, TrWords.rptActive.tr(), o?.active),
      (theme.red, TrWords.rptCanceled.tr(), o?.canceled),
    ];
    final total = o?.total ?? 0;
    String percent(int n) => '${total == 0 ? 0 : (n * 100 / total).round()}%';
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: theme.panelDecor.copyWith(borderRadius: 20.circular),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  TrWords.rptTasks.tr(),
                  style: theme.textStyle.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w700),
                ),
              ),
              Text('${TrWords.rptTotalN.tr()} ', style: theme.cardSubtitle.copyWith(fontSize: 13.sp)),
              o == null
                  ? ShimmerBox(width: 28, height: 14, radius: 6)
                  : Text(
                      '$total',
                      style: theme.textStyle.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w700),
                    ),
            ],
          ),
          12.h.height,
          o == null
              ? ShimmerBox(height: 8, radius: 4)
              : SizedBox(
                  height: 8.h,
                  child: total == 0
                      ? DecoratedBox(
                          decoration: BoxDecoration(color: theme.cardColorLight, borderRadius: 4.circular),
                        )
                      : Row(
                          spacing: 3.w,
                          children: [
                            for (final (color, _, n) in parts)
                              if ((n ?? 0) > 0)
                                Expanded(
                                  flex: n!,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(color: color, borderRadius: 4.circular),
                                  ),
                                ),
                          ],
                        ),
                ),
          12.h.height,
          Row(
            spacing: 8.w,
            children: [
              for (final (color, label, n) in parts)
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: Color.alphaBlend(color.withValues(alpha: 0.08), theme.cardColor),
                      borderRadius: 14.circular,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4.h,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8.w,
                              height: 8.w,
                              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                            ),
                            const Spacer(),
                            n == null
                                ? ShimmerBox(width: 26, height: 12, radius: 6)
                                : Text(percent(n), style: theme.cardSubtitle.copyWith(fontSize: 11.sp)),
                          ],
                        ),
                        n == null
                            ? ShimmerBox(width: 40, height: 20, radius: 6)
                            : Text(
                                '$n',
                                style: theme.textStyle.copyWith(
                                  fontSize: 20.sp,
                                  height: 24 / 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                        Text(label, maxLines: 1, style: theme.cardSubtitle.copyWith(fontSize: 12.sp)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          12.h.height,
          Material(
            color: theme.cardColorLight,
            borderRadius: 14.circular,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onOpenTasks,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        TrWords.rptUnfinished.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.cardSubtitle.copyWith(fontSize: 13.sp),
                      ),
                    ),
                    10.w.width,
                    o == null
                        ? ShimmerBox(width: 70, height: 16, radius: 6)
                        : Text(
                            IncomeCard.amount(o.unfinishedValue, currency),
                            style: theme.textStyle.copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: theme.info,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                    4.w.width,
                    AppIcon(AppIcons.right, size: 16.sp, color: theme.grayText),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
