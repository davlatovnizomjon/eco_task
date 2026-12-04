import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:eco_task/constants/constants.dart';

/// A shimmering gray block that stands in for one value (a number, a line of text, a tile) while it loads. Put it
/// exactly where the value will appear, so the page keeps its shape.
class ShimmerBox extends StatelessWidget {
  /// Width in design pixels; null fills the available width.
  final double? width;

  /// Height in design pixels.
  final double height;

  /// Corner radius in design pixels.
  final double radius;

  /// Builds the block.
  const ShimmerBox({super.key, this.width, required this.height, this.radius = 6});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: theme.cardColorLight,
      highlightColor: Color.lerp(theme.cardColor, theme.cardColorLight, 0.4)!,
      period: const Duration(milliseconds: 1400),
      child: Container(
        width: width?.w,
        height: height.h,
        decoration: BoxDecoration(color: theme.cardColorLight, borderRadius: radius.r.circular),
      ),
    );
  }
}
