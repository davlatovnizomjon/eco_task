import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/shimmer_box.dart';

import 'task_card_frame.dart';

/// Loading state of the admin's list (boards 1.6, 1.9): placeholder cards with the real card's frame — gray left edge, the
/// code and status line, the title line and four glyph-and-text rows — whose blocks shimmer.
class AdminTaskSkeleton extends StatelessWidget {
  /// Number of placeholder cards.
  final int count;

  /// Builds the placeholders.
  const AdminTaskSkeleton({super.key, this.count = 5});

  /// Text-line widths of the four rows.
  static const _rows = [190.0, 110.0, 90.0, 80.0];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: TrWords.coLoadingA11y.tr(),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
        itemCount: count,
        separatorBuilder: (_, _) => 10.h.height,
        itemBuilder: (_, _) => TaskCardFrame(
          edge: theme.line,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6.h,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [ShimmerBox(width: 76, height: 14, radius: 7), ShimmerBox(width: 84, height: 14, radius: 7)],
              ),
              const FractionallySizedBox(widthFactor: 0.7, child: ShimmerBox(height: 18, radius: 8)),
              for (final w in _rows)
                Row(
                  children: [
                    const ShimmerBox(width: 16, height: 16, radius: 5),
                    8.w.width,
                    ShimmerBox(width: w, height: 12, radius: 6),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
