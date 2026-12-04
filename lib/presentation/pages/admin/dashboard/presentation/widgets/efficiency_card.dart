import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/ring_chart.dart';
import 'package:eco_task/presentation/public/widgets/shimmer_box.dart';

/// "Jamoa samaradorligi": the share of this week's tasks that are done as a ring, a sentence, the change against last
/// week and the team illustration. A week without tasks shows an empty ring. Tapping opens the reports tab.
class EfficiencyCard extends StatelessWidget {
  /// Tasks due this week.
  final int total;

  /// Share of them that is done, 0-100.
  final int percent;

  /// Change against the previous week in percent points; zero hides the pill.
  final int delta;

  /// Tap handler.
  final VoidCallback onTap;

  /// True while the numbers load: an empty ring and shimmering lines stand in for them.
  final bool loading;

  /// Builds the card.
  const EfficiencyCard({
    super.key,
    this.total = 0,
    this.percent = 0,
    this.delta = 0,
    required this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final tone = delta < 0 ? theme.red : theme.primary;
    return Material(
      color: theme.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: 18.circular,
        side: BorderSide(color: theme.primary.withValues(alpha: 0.18)),
      ),
      child: Ink(
        decoration: BoxDecoration(gradient: LinearGradient(colors: [theme.cardColor, theme.primaryTint])),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(
                right: 8.w,
                bottom: 8.h,
                child: Image.asset(AppImages.team, width: 96.w, height: 58.w, excludeFromSemantics: true),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                child: Row(
                  children: [
                    RingChart(
                      size: 86.w,
                      thickness: 8.w,
                      total: 100,
                      track: theme.primary.withValues(alpha: 0.16),
                      segments: [(value: loading ? 0 : percent, color: theme.primary)],
                      child: Text(
                        '${loading ? 0 : percent}%',
                        style: theme.textStyle.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: total == 0 || loading ? theme.grayText : theme.text,
                        ),
                      ),
                    ),
                    12.w.width,
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: 84.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                TrWords.admEffTitle.tr(),
                                style: theme.textStyle.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w700),
                              ),
                            ),
                            6.h.height,
                            if (loading) ...[
                              ShimmerBox(height: 12, radius: 5),
                              6.h.height,
                              ShimmerBox(width: 100, height: 12, radius: 5),
                              6.h.height,
                              ShimmerBox(width: 52, height: 22, radius: 11),
                            ] else
                              Text(
                                total == 0 ? TrWords.admEffNone.tr() : TrWords.admEffText.tr(args: ['$percent']),
                                style: theme.textStyle.copyWith(
                                  fontSize: 12.5.sp,
                                  height: 17 / 12.5,
                                  fontWeight: FontWeight.w400,
                                  color: theme.textSecondary,
                                ),
                              ),
                            if (!loading && delta != 0) ...[
                              6.h.height,
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                decoration: BoxDecoration(
                                  color: tone.withValues(alpha: 0.16),
                                  borderRadius: 11.circular,
                                ),
                                child: Text(
                                  delta > 0 ? '↑ +$delta%' : '↓ $delta%',
                                  style: theme.textStyle.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: tone,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
