import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:eco_task/constants/constants.dart';

/// The two placeholder rows of the contacts card while it loads: a 40 px tile and two text lines each, a hairline between.
/// Only the blocks shimmer; the hairline stays outside the sweep.
class ContactSkeleton extends StatelessWidget {
  /// Builds the rows.
  const ContactSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ContactSkeletonRow(label: 96, value: 160),
        Container(height: 0.5, color: theme.line),
        const ContactSkeletonRow(label: 96, value: 120),
      ],
    );
  }
}

/// One placeholder row (tile, a short label line, a longer value line) with the height of a contact row.
class ContactSkeletonRow extends StatelessWidget {
  /// Width of the label line in logical pixels.
  final double label;

  /// Width of the value line in logical pixels.
  final double value;

  /// Builds the row.
  const ContactSkeletonRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    Widget block(double width, double height, double radius) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: theme.cardColorLight, borderRadius: BorderRadius.circular(radius)),
    );
    return Shimmer.fromColors(
      baseColor: theme.cardColorLight,
      highlightColor: theme.cardColor,
      child: Container(
        constraints: BoxConstraints(minHeight: 68.h),
        padding: EdgeInsets.fromLTRB(16.w, 0, 14.w, 0),
        child: Row(
          children: [
            block(40.w, 40.w, 12),
            14.w.width,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [block(label.w, 12.h, 8), 6.h.height, block(value.w, 16.h, 8)],
            ),
          ],
        ),
      ),
    );
  }
}
