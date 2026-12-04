import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

/// Card of the notifications inbox: kind marker, title + time, message and an unread dot; unread cards are tinted.
class NotificationRow extends StatelessWidget {
  /// Round leading marker (`ToneCircle`).
  final Widget leading;

  /// Headline of the notification.
  final String title;

  /// Time label at the right of the headline.
  final String time;

  /// Message text under the headline.
  final String message;

  /// Whether the notification is unread: bold title, green time and a dot.
  final bool unread;

  /// Tap handler.
  final VoidCallback? onTap;

  /// Builds the row.
  const NotificationRow({
    super.key,
    required this.leading,
    required this.title,
    required this.time,
    required this.message,
    this.unread = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: unread ? Color.alphaBlend(theme.primary.withValues(alpha: 0.05), theme.cardColor) : theme.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: 16.circular,
        side: BorderSide(color: theme.line),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              leading,
              12.w.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textStyle.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        8.w.width,
                        Text(
                          time,
                          style: theme.textStyle.copyWith(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            color: theme.grayText,
                          ),
                        ),
                      ],
                    ),
                    3.h.height,
                    Text(
                      message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textStyle.copyWith(
                        fontSize: 14.sp,
                        height: 19 / 14,
                        fontWeight: FontWeight.w400,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (unread) ...[
                12.w.width,
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(color: theme.primary, shape: BoxShape.circle),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
