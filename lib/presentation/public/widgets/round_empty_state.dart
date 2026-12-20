import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

import 'app_icon.dart';

/// Empty list of the client screens: an 88 px round tinted tile with a glyph, a headline, a gray sentence and, when
/// given, an [action] under them. Centred and STILL: dragging never moves an empty state (no bounce, no stretch) and there
/// is no pull-to-refresh on it.
class RoundEmptyState extends StatelessWidget {
  /// SVG asset of the glyph.
  final String icon;

  /// Headline.
  final String title;

  /// Sentence under the headline.
  final String message;

  /// Button under the sentence; null for none.
  final Widget? action;

  /// Builds the state.
  const RoundEmptyState({super.key, required this.icon, required this.title, required this.message, this.action});

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      // No stretch or glow at the edges either.
      behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          // Scrolls only when the content cannot fit (a very small screen), and never past its ends.
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88.w,
                      height: 88.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.primaryTint,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: theme.primary.withValues(alpha: 0.22),
                            offset: Offset(0, 6.h),
                            blurRadius: 16.r,
                            spreadRadius: -6.r,
                          ),
                        ],
                      ),
                      child: AppIcon(icon, size: 40.sp, color: theme.primary),
                    ),
                    18.h.height,
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: theme.textStyle.copyWith(fontSize: 20.sp, height: 26 / 20, fontWeight: FontWeight.w700),
                    ),
                    6.h.height,
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 300.w),
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: theme.cardSubtitle.copyWith(fontSize: 14.sp, height: 20 / 14, color: theme.grayText),
                      ),
                    ),
                    if (action != null) ...[26.h.height, action!],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
