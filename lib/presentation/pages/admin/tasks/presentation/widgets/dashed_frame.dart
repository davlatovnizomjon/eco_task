import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

/// Draws a 1.5 px dashed outline over [child] (design `border: 1.5px dashed`): the "add a photo" tile and the card of a
/// task nobody is assigned to.
class DashedFrame extends StatelessWidget {
  /// Corner radius of the outline.
  final double radius;

  /// Content under the outline.
  final Widget child;

  /// Builds the frame.
  const DashedFrame({super.key, required this.radius, required this.child});

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _DashedPainter(color: theme.line, radius: radius),
    child: child,
  );
}

/// Paints the dashes along the rounded outline.
class _DashedPainter extends CustomPainter {
  /// Color of the dashes.
  final Color color;

  /// Corner radius of the outline.
  final double radius;

  /// Builds the painter.
  const _DashedPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.75), Radius.circular(radius - 0.75)));
    for (final metric in outline.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += 7.5) {
        canvas.drawPath(metric.extractPath(start, start + 4.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) => old.color != color || old.radius != radius;
}
