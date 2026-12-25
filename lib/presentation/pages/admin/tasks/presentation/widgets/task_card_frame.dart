import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

/// Surface of a card in the admin's list (design `.tcard`): 18 px corners, a hairline border and a 4 px [edge] on the left
/// that follows the corners and thins out into the hairline.
class TaskCardFrame extends StatelessWidget {
  /// Color of the left edge.
  final Color edge;

  /// Tap handler; null for a placeholder card.
  final VoidCallback? onTap;

  /// Content of the card.
  final Widget child;

  /// Space around [child], the border included; null for the list card's.
  final EdgeInsets? padding;

  /// Builds the surface.
  const TaskCardFrame({super.key, required this.edge, required this.child, this.onTap, this.padding});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FramePainter(edge: edge, line: theme.line, fill: theme.cardColor, radius: 18.r, edgeWidth: 4.w),
      child: Material(
        type: MaterialType.transparency,
        clipBehavior: Clip.antiAlias,
        borderRadius: 18.circular,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding ?? EdgeInsets.fromLTRB(18.w, 12.h, 15.w, 12.h), child: child),
        ),
      ),
    );
  }
}

/// Paints the border ring (the hairline, then the colored left part) and the surface inside it.
class _FramePainter extends CustomPainter {
  /// Color of the left edge.
  final Color edge;

  /// Color of the hairline on the other three sides.
  final Color line;

  /// Color of the surface.
  final Color fill;

  /// Outer corner radius.
  final double radius;

  /// Width of the left edge.
  final double edgeWidth;

  /// Builds the painter.
  const _FramePainter({
    required this.edge,
    required this.line,
    required this.fill,
    required this.radius,
    required this.edgeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    /// Width of the hairline.
    const hair = 1.0;
    final outer = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas.drawRRect(outer, Paint()..color = line);
    // The two border colors meet on the line from the outer corner to the inner one, as in CSS.
    final reach = radius * hair / edgeWidth;
    canvas.save();
    canvas.clipPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(radius, reach)
        ..lineTo(radius, size.height - reach)
        ..lineTo(0, size.height)
        ..close(),
    );
    canvas.drawRRect(outer, Paint()..color = edge);
    canvas.restore();
    final left = Radius.elliptical(radius - edgeWidth, radius - hair);
    final right = Radius.circular(radius - hair);
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        edgeWidth,
        hair,
        size.width - hair,
        size.height - hair,
        topLeft: left,
        bottomLeft: left,
        topRight: right,
        bottomRight: right,
      ),
      Paint()..color = fill,
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.edge != edge || old.line != line || old.fill != fill || old.radius != radius || old.edgeWidth != edgeWidth;
}
