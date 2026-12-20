import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

/// Red-tinted card of a canceled order: the heading "Bekor qilish sababi", the day it was canceled and the reason the
/// client wrote.
class CancelReasonCard extends StatelessWidget {
  /// Reason given at cancellation.
  final String reason;

  /// Moment of the cancellation; null hides the day.
  final DateTime? at;

  /// Builds the card.
  const CancelReasonCard({super.key, required this.reason, this.at});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Color.alphaBlend(theme.red.withValues(alpha: 0.05), theme.cardColor),
        borderRadius: 18.circular,
        border: Border.all(color: Color.alphaBlend(theme.red.withValues(alpha: 0.3), theme.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon(AppIcons.ban, size: 18.sp, color: theme.red),
              8.w.width,
              Expanded(
                child: Text(
                  TrWords.coCancelCard.tr(),
                  style: theme.textStyle.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w600, color: theme.red),
                ),
              ),
              if (at != null) Text(DateFormatter.day(at!), style: theme.cardSubtitle.copyWith(fontSize: 12.sp)),
            ],
          ),
          6.h.height,
          Text(
            reason,
            style: theme.textStyle.copyWith(height: 22 / 15, fontWeight: FontWeight.w400, color: theme.textSecondary),
          ),
        ],
      ),
    );
  }
}
