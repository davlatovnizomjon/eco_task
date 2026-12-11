import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/shimmer_box.dart';

/// Loading state of the admin's list (board 1.9): three placeholder cards with the real card's frame — gray left edge, the
/// code and status line, the title line and four glyph-and-text rows — whose blocks shimmer.
class AdminTaskSkeleton extends StatelessWidget {
  /// Builds the placeholders.
  const AdminTaskSkeleton({super.key});

  /// Text-line widths of the four rows.
  static const _rows = [190.0, 110.0, 90.0, 80.0];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: TrWords.coLoadingA11y.tr(),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
        itemCount: 3,
        separatorBuilder: (_, _) => 10.h.height,
        itemBuilder: (_, _) => Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: 18.circular,
            border: Border.all(color: theme.line),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4.w, color: theme.line),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ShimmerBox(width: 76, height: 14, radius: 7),
                            ShimmerBox(width: 84, height: 14, radius: 7),
                          ],
                        ),
                        6.h.height,
                        FractionallySizedBox(widthFactor: 0.7, child: ShimmerBox(height: 18, radius: 8)),
                        6.h.height,
                        for (final w in _rows) ...[
                          Padding(
                            padding: EdgeInsets.only(bottom: 6.h),
                            child: Row(
                              children: [
                                ShimmerBox(width: 16, height: 16, radius: 5),
                                8.w.width,
                                ShimmerBox(width: w, height: 12, radius: 6),
                              ],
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
        ),
      ),
    );
  }
}
