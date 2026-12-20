import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// One way to reach the dispatcher: a 40 px tinted tile, the small gray label over the 16 px bold value, and a chevron.
/// Rows are at least 68 px tall; every row but the first has a hairline above.
class ContactRow extends StatelessWidget {
  /// True for the first row of the card (no hairline above).
  final bool first;

  /// Glyph of the tile.
  final String icon;

  /// Color family of the tile.
  final StatusTone tone;

  /// Small gray line (what the row does).
  final String label;

  /// Bold line (the phone number or the Telegram username).
  final String value;

  /// Tap handler.
  final VoidCallback onTap;

  /// Builds the row.
  const ContactRow({
    super.key,
    required this.first,
    required this.icon,
    required this.tone,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: 68.h),
        padding: EdgeInsets.fromLTRB(16.w, 0, 14.w, 0),
        decoration: BoxDecoration(
          border: first ? null : Border(top: BorderSide(color: theme.line, width: 0.5)),
        ),
        child: Row(
          children: [
            AppIcon.tile(icon, tone: tone, size: 40),
            14.w.width,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: theme.cardSubtitle),
                  1.h.height,
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textStyle.copyWith(fontSize: 16.sp, height: 22 / 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            AppIcon(AppIcons.right, size: 18.sp, color: theme.grayText),
          ],
        ),
      ),
    );
  }
}
