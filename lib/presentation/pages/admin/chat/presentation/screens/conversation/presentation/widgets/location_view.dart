import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/chat_message.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// The body of a location message (board 3.1): a small drawn map with a red pin (a tap opens the maps app on that
/// place) and, under it, the address line with a pin glyph. [color] is the text color of the bubble.
class LocationView extends StatelessWidget {
  /// The shared place.
  final ChatLocation location;

  /// Text color of the bubble the view sits in.
  final Color color;

  /// Builds the view.
  const LocationView({super.key, required this.location, required this.color});

  /// Opens the maps app on the place.
  Future<void> _open() => launchUrl(
    Uri.parse('https://www.google.com/maps/search/?api=1&query=${location.latitude},${location.longitude}'),
    mode: LaunchMode.externalApplication,
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 224.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            label: TrWords.chatOpenMap.tr(),
            child: GestureDetector(
              onTap: _open,
              child: ClipRRect(
                borderRadius: 12.circular,
                child: SizedBox(
                  width: double.infinity,
                  height: 120.h,
                  child: CustomPaint(painter: _MapPainter(theme.primary)),
                ),
              ),
            ),
          ),
          6.h.height,
          Row(
            children: [
              AppIcon(AppIcons.pin, size: 16.sp, color: color.withValues(alpha: 0.8)),
              6.w.width,
              Expanded(
                child: Text(
                  location.place.isEmpty
                      ? '${location.latitude.toStringAsFixed(5)}, ${location.longitude.toStringAsFixed(5)}'
                      : location.place,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(
                    fontSize: 13.sp,
                    height: 18 / 13,
                    fontWeight: FontWeight.w400,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Paints the schematic map of the board: pale green ground, blocks, white streets and a red pin with a soft halo.
class _MapPainter extends CustomPainter {
  /// Brand color of the pin's halo.
  final Color accent;

  /// Builds the painter.
  const _MapPainter(this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 240, sy = size.height / 120;
    canvas.scale(sx, sy);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 240, 120), Paint()..color = const Color(0xFFE8F1EA));
    final block = Paint()..color = const Color(0xFFD6E8DA);
    for (final r in const [
      Rect.fromLTWH(10, 12, 46, 30),
      Rect.fromLTWH(104, 14, 38, 44),
      Rect.fromLTWH(182, 10, 48, 34),
    ]) {
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), block);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(186, 86, 44, 26), const Radius.circular(4)),
      Paint()..color = const Color(0xFFCFE3F4),
    );
    final road = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(0, 84)
        ..cubicTo(60, 70, 90, 96, 150, 78)
        ..quadraticBezierTo(220, 60, 240, 66),
      road..strokeWidth = 10,
    );
    canvas.drawLine(const Offset(70, 0), const Offset(92, 120), road..strokeWidth = 8);
    canvas.drawLine(const Offset(168, 0), const Offset(150, 120), road..strokeWidth = 6);
    canvas.translate(120, 58);
    canvas.drawCircle(Offset.zero, 16, Paint()..color = accent.withValues(alpha: 0.18));
    canvas.drawPath(
      Path()
        ..moveTo(0, -14)
        ..cubicTo(-7, -14, -11, -9, -11, -4)
        ..cubicTo(-11, 4, 0, 12, 0, 12)
        ..cubicTo(0, 12, 11, 4, 11, -4)
        ..cubicTo(11, -9, 7, -14, 0, -14)
        ..close(),
      Paint()..color = const Color(0xFFE5484D),
    );
    canvas.drawCircle(const Offset(0, -4), 4, Paint()..color = const Color(0xFFFFFFFF));
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.accent != accent;
}
