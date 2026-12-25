import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

import 'detail_card.dart';

/// Why the task was canceled or not done, with the day it happened.
class CancelReasonCard extends StatelessWidget {
  /// The reason as typed.
  final String reason;

  /// When it happened; null when the log does not say.
  final DateTime? at;

  /// Builds the card.
  const CancelReasonCard({super.key, required this.reason, this.at});

  @override
  Widget build(BuildContext context) {
    return DetailCard(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7.w,
                height: 7.w,
                decoration: BoxDecoration(color: theme.red, shape: BoxShape.circle),
              ),
              8.w.width,
              Expanded(
                child: Text(
                  TrWords.coCancelCard.tr(),
                  style: theme.textStyle.copyWith(fontSize: 14.sp, height: 18 / 14, fontWeight: FontWeight.w600),
                ),
              ),
              if (at != null)
                Text('${DateFormatter.day(at!)} ${at!.year}', style: theme.cardSubtitle.copyWith(fontSize: 12.sp)),
            ],
          ),
          4.h.height,
          Text(
            reason,
            style: theme.textStyle.copyWith(
              fontSize: 14.sp,
              height: 20 / 14,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: FontWeight.w400,
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
