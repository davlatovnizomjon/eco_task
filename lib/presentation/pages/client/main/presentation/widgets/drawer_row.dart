import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// One row of the client's menu: a 36 px tinted tile with the glyph, the title (15 px), then optionally a small gray
/// [value] (the current language), a red [badge] count and a chevron. A [danger] row (sign-out) is red and bold and has no
/// chevron. Rows are at least 56 px tall and splash on a press.
class DrawerRow extends StatelessWidget {
  /// SVG asset of the tile glyph.
  final String icon;

  /// Color family of the tile.
  final StatusTone tone;

  /// Title of the row.
  final String title;

  /// Small gray text before the chevron (the chosen language); hidden when null.
  final String? value;

  /// Red count before the chevron; hidden when 0.
  final int badge;

  /// True for the sign-out row: red, bold, no chevron.
  final bool danger;

  /// Tap handler.
  final VoidCallback onTap;

  /// Builds the row.
  const DrawerRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.tone = StatusTone.primary,
    this.value,
    this.badge = 0,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: 12.circular,
        child: Container(
          constraints: BoxConstraints(minHeight: 56.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              AppIcon.tile(icon, tone: danger ? StatusTone.error : tone, size: 36),
              12.w.width,
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(
                    fontSize: 15.sp,
                    fontWeight: danger ? FontWeight.w600 : FontWeight.w500,
                    color: danger ? theme.red : theme.text,
                  ),
                ),
              ),
              if (value != null) ...[8.w.width, Text(value!, style: theme.cardSubtitle)],
              if (badge > 0) ...[
                8.w.width,
                Container(
                  constraints: BoxConstraints(minWidth: 20.w),
                  height: 20.w,
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: theme.red, borderRadius: 10.circular),
                  child: Text(
                    '$badge',
                    style: theme.textStyle.copyWith(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFFFFFFF),
                    ),
                  ),
                ),
              ],
              if (!danger) ...[8.w.width, AppIcon(AppIcons.right, size: 18.sp, color: theme.grayText)],
            ],
          ),
        ),
      ),
    );
  }
}
