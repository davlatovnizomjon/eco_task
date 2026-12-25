import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

/// One card of the admin's inbox (board 1.10): the title with a green dot while unread, the message under it and the date
/// at the bottom.
class NotificationItem extends StatelessWidget {
  /// Headline.
  final String title;

  /// Full date and time.
  final String time;

  /// Message under the headline.
  final String message;

  /// True until the entry has been opened.
  final bool unread;

  /// Opens the entry.
  final VoidCallback onTap;

  /// Builds the card.
  const NotificationItem({
    super.key,
    required this.title,
    required this.time,
    required this.message,
    required this.unread,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: theme.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: 18.circular,
        side: BorderSide(color: theme.line),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 13.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4.h,
            children: [
              Row(
                children: [
                  if (unread) ...[
                    Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: BoxDecoration(color: theme.primary, shape: BoxShape.circle),
                    ),
                    8.w.width,
                  ],
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textStyle.copyWith(
                        fontSize: 15.sp,
                        height: 20 / 15,
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textStyle.copyWith(
                  fontSize: 13.sp,
                  height: 18 / 13,
                  fontWeight: FontWeight.w400,
                  color: theme.textSecondary,
                ),
              ),
              Text(
                time,
                style: theme.textStyle.copyWith(
                  fontSize: 12.sp,
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: theme.grayText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
