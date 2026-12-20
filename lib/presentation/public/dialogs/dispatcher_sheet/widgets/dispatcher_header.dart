import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// Header of the dispatcher sheet: the title "Dispetcher" with, under it, the working hours ([description]) — or a shimmer
/// line while the contacts [loading], or nothing when there are none — and the close button at the right.
class DispatcherHeader extends StatelessWidget {
  /// Line under the title (the working hours); empty hides it.
  final String description;

  /// True until the first answer (or failure) arrives: the line shimmers as a placeholder.
  final bool loading;

  /// Builds the header.
  const DispatcherHeader({super.key, required this.description, required this.loading});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 8.w, 16.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TrWords.coDispTitle.tr(),
                  style: theme.textStyle.copyWith(fontSize: 18.sp, height: 24 / 18, fontWeight: FontWeight.w700),
                ),
                if (loading) ...[
                  5.h.height,
                  Shimmer.fromColors(
                    baseColor: theme.cardColorLight,
                    highlightColor: theme.cardColor,
                    child: Container(
                      width: 150.w,
                      height: 14.h,
                      decoration: BoxDecoration(color: theme.cardColorLight, borderRadius: 6.circular),
                    ),
                  ),
                ] else if (description.isNotEmpty) ...[
                  2.h.height,
                  Text(description, style: theme.cardSubtitle),
                ],
              ],
            ),
          ),
          Semantics(
            button: true,
            label: TrWords.coSheetClose.tr(),
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 40.w,
                height: 40.w,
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
