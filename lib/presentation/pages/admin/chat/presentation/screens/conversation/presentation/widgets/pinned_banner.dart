import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// The strip under the room's bar that shows the pinned message (board 3.1): a green edge, the green caption and the
/// text on one line, and a pin glyph at the end. The pin is removed from the message's menu.
class PinnedBanner extends StatelessWidget {
  /// Text of the pinned message.
  final String text;

  /// Builds the strip.
  const PinnedBanner({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(bottom: BorderSide(color: theme.line, width: 0.5)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 3.w,
              decoration: BoxDecoration(color: theme.primary, borderRadius: 2.circular),
            ),
            10.w.width,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    TrWords.ch2Pinned.tr(),
                    style: theme.textStyle.copyWith(
                      fontSize: 13.sp,
                      height: 17 / 13,
                      fontWeight: FontWeight.w700,
                      color: theme.primary,
                    ),
                  ),
                  Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.cardSubtitle.copyWith(fontSize: 13.sp, height: 18 / 13),
                  ),
                ],
              ),
            ),
            10.w.width,
            AppIcon(AppIcons.pushpin, size: 18.sp, color: theme.grayText),
          ],
        ),
      ),
    );
  }
}
