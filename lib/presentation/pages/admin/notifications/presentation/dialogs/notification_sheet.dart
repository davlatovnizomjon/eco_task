import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/notification_model.dart';
import 'package:eco_task/presentation/public/dialogs/floating_sheet.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

import '../notification_texts.dart';

/// One inbox entry in full (board 1.11): the title with its date and a close button, and the whole message. When the entry
/// is about a task, a tap on the message opens it.
class NotificationSheet extends StatelessWidget {
  /// Entry shown.
  final NotificationModel item;

  /// Builds the sheet; use [show].
  const NotificationSheet({super.key, required this.item});

  /// Opens the sheet; completes with true when the person asked to open the entry's task.
  static Future<bool> show(BuildContext context, NotificationModel item) async =>
      await FloatingSheet.show<bool>(context, NotificationSheet(item: item)) ?? false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 8.h, 8.w, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 6.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.adminTitle,
                        style: theme.textStyle.copyWith(
                          fontSize: 18.sp,
                          height: 24 / 18,
                          leadingDistribution: TextLeadingDistribution.even,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      2.h.height,
                      Text(
                        DateFormatter.full(item.at),
                        style: theme.textStyle.copyWith(
                          fontSize: 12.sp,
                          height: 17 / 12,
                          leadingDistribution: TextLeadingDistribution.even,
                          fontWeight: FontWeight.w400,
                          color: theme.grayText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              8.w.width,
              Semantics(
                button: true,
                label: TrWords.coSheetClose.tr(),
                child: InkResponse(
                  onTap: () => Navigator.pop(context),
                  radius: 22,
                  child: SizedBox(
                    width: 40.w,
                    height: 40.w,
                    child: Center(
                      child: AppIcon(AppIcons.x, size: 22.sp, color: theme.textSecondary),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            child: InkWell(
              onTap: item.taskId.isEmpty ? null : () => Navigator.pop(context, true),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 22.h),
                child: Text(
                  item.adminFullBody,
                  style: theme.textStyle.copyWith(
                    fontSize: 14.sp,
                    height: 20 / 14,
                    leadingDistribution: TextLeadingDistribution.even,
                    fontWeight: FontWeight.w400,
                    color: theme.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
