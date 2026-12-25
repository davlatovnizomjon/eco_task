import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

import '../../../../widgets/dashed_frame.dart';

/// Dashed card of a task nobody is assigned to; a tap opens the choice of workers.
class NoStaffCard extends StatelessWidget {
  /// Opens the choice of workers.
  final VoidCallback onTap;

  /// Builds the card.
  const NoStaffCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return DashedFrame(
      radius: 18.r,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: 18.circular,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(15.5.w),
            child: Row(
              children: [
                AppIcon(AppIcons.userPlus, size: 22.sp, color: theme.grayText),
                12.w.width,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        TrWords.admNoStaff.tr(),
                        style: theme.textStyle.copyWith(fontSize: 14.sp, height: 18 / 14, fontWeight: FontWeight.w600),
                      ),
                      1.h.height,
                      Text(
                        TrWords.admNoStaffD.tr(),
                        style: theme.cardSubtitle.copyWith(fontSize: 12.sp, height: 15 / 12),
                      ),
                    ],
                  ),
                ),
                12.w.width,
                AppIcon(AppIcons.rightThin, size: 18.sp, color: theme.grayText),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
