import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// One 46 px "name — value" row of a task card, with a hairline above every row but the first. The value stays on one
/// line at the right end.
class FactRow extends StatelessWidget {
  /// Leading glyph; null for the rows of "Hisob-kitob".
  final String? icon;

  /// Name of the value.
  final String label;

  /// The value.
  final String value;

  /// Color of the value; the text color when null.
  final Color? color;

  /// Weight of the value.
  final FontWeight weight;

  /// True for a price that no longer counts.
  final bool struck;

  /// True for the first row: no hairline above.
  final bool first;

  /// Tap handler; a chevron is drawn when set.
  final VoidCallback? onTap;

  /// Builds the row.
  const FactRow({
    super.key,
    this.icon,
    required this.label,
    required this.value,
    this.color,
    this.weight = FontWeight.w600,
    this.struck = false,
    this.first = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!first)
          Container(
            height: 0.5,
            margin: EdgeInsets.only(left: (icon == null ? 14 : 38).w),
            color: theme.line,
          ),
        InkWell(
          onTap: onTap,
          child: Container(
            height: 46.h,
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Row(
              children: [
                if (icon != null) ...[AppIcon(icon!, size: 16.sp, color: theme.grayText), 8.w.width],
                Text(
                  label,
                  style: theme.textStyle.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: theme.textSecondary,
                  ),
                ),
                16.w.width,
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textStyle.copyWith(
                      fontSize: 14.sp,
                      fontWeight: weight,
                      color: color ?? theme.text,
                      decoration: struck ? TextDecoration.lineThrough : null,
                      decorationColor: color,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (onTap != null) ...[8.w.width, AppIcon(AppIcons.rightThin, size: 18.sp, color: theme.grayText)],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
