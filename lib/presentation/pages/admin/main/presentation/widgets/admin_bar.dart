import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// Header of an admin page (design `.hero.ih`): a leading button, the page title at the left and trailing actions, on a
/// translucent surface with a hairline underneath.
class AdminBar extends StatelessWidget {
  /// Page title.
  final String title;

  /// Leading button: the menu on the home page, the back arrow on a pushed one.
  final Widget leading;

  /// Trailing buttons.
  final List<Widget> actions;

  /// True for the lower header of a form page (board 2.7).
  final bool compact;

  /// Builds the header.
  const AdminBar({
    super.key,
    required this.title,
    required this.leading,
    this.actions = const [],
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: compact
          ? EdgeInsets.fromLTRB(4.w, MediaQuery.of(context).padding.top + 8.h, 12.w, 8.h)
          : EdgeInsets.fromLTRB(6.w, MediaQuery.of(context).padding.top + 8.h, 2.w, 12.h),
      decoration: BoxDecoration(
        color: theme.cardColor.withValues(alpha: 0.92),
        border: Border(bottom: BorderSide(color: theme.line, width: 0.5)),
      ),
      child: SizedBox(
        height: 44.h,
        child: Row(
          children: [
            leading,
            (compact ? 10 : 4).w.width,
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textStyle.copyWith(
                  fontSize: 20.sp,
                  height: 26 / 20,
                  leadingDistribution: TextLeadingDistribution.even,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            for (final (i, action) in actions.indexed) ...[if (i > 0) 2.w.width, action],
          ],
        ),
      ),
    );
  }
}

/// One 44 px header button: a 24 px glyph in the text color with an optional red count badge at its top right.
class AdminBarAction extends StatelessWidget {
  /// SVG asset of the glyph.
  final String icon;

  /// Screen-reader name.
  final String label;

  /// Unread count; the badge is hidden when 0.
  final int badge;

  /// Tap handler.
  final VoidCallback onTap;

  /// Glyph color; defaults to the text color.
  final Color? color;

  /// Edge of the glyph.
  final double glyph;

  /// Builds the button.
  const AdminBarAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
    this.color,
    this.glyph = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44.w,
            height: 44.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppIcon(icon, size: glyph.sp, color: color ?? theme.text),
                if (badge > 0)
                  Positioned(
                    top: 3.h,
                    right: 1.w,
                    child: Container(
                      constraints: BoxConstraints(minWidth: 20.w),
                      height: 20.w,
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.red,
                        borderRadius: 10.circular,
                        border: Border.all(color: theme.cardColor, width: 2),
                      ),
                      child: Text(
                        badge > 99 ? '99+' : '$badge',
                        style: theme.textStyle.copyWith(
                          fontSize: 10.sp,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFFFFFFF),
                        ),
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
