import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

/// One flat row of the client's inbox: a green dot and a tinted background while unread, the title with the time at the
/// right and the message under them (two lines at most), closed by a hairline.
class NotificationItem extends StatelessWidget {
  /// Headline.
  final String title;

  /// Short time at the right.
  final String time;

  /// Message under the headline.
  final String message;

  /// True until the entry has been opened.
  final bool unread;

  /// False for the last row, which has no hairline.
  final bool divider;

  /// Opens the entry.
  final VoidCallback onTap;

  /// Builds the row.
  const NotificationItem({
    super.key,
    required this.title,
    required this.time,
    required this.message,
    required this.unread,
    required this.onTap,
    this.divider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: unread ? Color.alphaBlend(theme.primary.withValues(alpha: 0.06), theme.cardColor) : theme.cardColor,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: BoxDecoration(
            border: divider ? Border(bottom: BorderSide(color: theme.line, width: 0.5)) : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 10.w,
                height: 10.w,
                margin: EdgeInsets.only(top: 6.h),
                decoration: unread ? BoxDecoration(color: theme.primary, shape: BoxShape.circle) : null,
              ),
              12.w.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4.h,
                  children: [
                    Row(
                      spacing: 8.w,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textStyle.copyWith(
                              fontSize: 16.sp,
                              height: 21 / 16,
                              fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                            ),
                          ),
                        ),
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
                    Text(
                      message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textStyle.copyWith(
                        fontSize: 14.sp,
                        height: 20 / 14,
                        fontWeight: FontWeight.w400,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
