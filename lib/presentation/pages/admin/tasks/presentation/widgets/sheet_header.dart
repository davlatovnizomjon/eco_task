import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// Top row of an admin sheet (boards 2.8–2.10): a 16 px title with an optional gray line under it and the close button.
class SheetHeader extends StatelessWidget {
  /// Title of the sheet.
  final String title;

  /// Gray line under the title; the row is then aligned to the top.
  final String? subtitle;

  /// Close handler; null disables the button.
  final VoidCallback? onClose;

  /// Builds the row.
  const SheetHeader({super.key, required this.title, this.subtitle, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, subtitle == null ? 6.h : 8.h, 8.w, 12.h),
      child: Row(
        crossAxisAlignment: subtitle == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textStyle.copyWith(
                    fontSize: 16.sp,
                    height: 22 / 16,
                    leadingDistribution: TextLeadingDistribution.even,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null) ...[
                  2.h.height,
                  Text(
                    subtitle!,
                    style: theme.cardSubtitle.copyWith(fontSize: 12.sp, height: 17 / 12),
                  ),
                ],
              ],
            ),
          ),
          8.w.width,
          Semantics(
            button: true,
            label: TrWords.coSheetClose.tr(),
            child: InkResponse(
              onTap: onClose,
              radius: 22,
              child: SizedBox.square(
                dimension: 40.w,
                child: Center(
                  child: AppIcon(AppIcons.x, size: 22.sp, color: theme.textSecondary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
