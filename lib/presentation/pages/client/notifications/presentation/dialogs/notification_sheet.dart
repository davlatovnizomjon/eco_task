import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// Bottom sheet with one notification in full: the title with the arrival time under it and a close button at the right,
/// the whole message and, when the entry leads somewhere, one wide button ("Buyurtmaga o‘tish", "Buyurtma berish",
/// "Yangilash").
class NotificationSheet extends StatelessWidget {
  /// When it arrived, already worded.
  final String time;

  /// Headline.
  final String title;

  /// Whole message.
  final String message;

  /// Label of the button.
  final String actionLabel;

  /// What the button does after the sheet closes; null hides the button.
  final VoidCallback? onAction;

  /// Builds the sheet.
  const NotificationSheet({
    super.key,
    required this.time,
    required this.title,
    required this.message,
    this.actionLabel = '',
    this.onAction,
  });

  /// Opens the sheet for an entry.
  static Future<void> show(
    BuildContext context, {
    required String time,
    required String title,
    required String message,
    String actionLabel = '',
    VoidCallback? onAction,
  }) => showBottomDialog<void>(
    NotificationSheet(time: time, title: title, message: message, actionLabel: actionLabel, onAction: onAction),
    context,
    // Board 3.2: 24 px corners, a 40 px handle and 12 from it to the title; every block pads its own sides.
    padding: EdgeInsets.only(top: 12.h),
    handleWidth: 40,
    radius: 24,
    barrierColor: const Color(0x380A140F),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 20.w, right: 8.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 6.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2.h,
                    children: [
                      Text(
                        title,
                        style: theme.textStyle.copyWith(fontSize: 20.sp, height: 26 / 20, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        time,
                        style: theme.textStyle.copyWith(
                          fontSize: 13.sp,
                          height: 18 / 13,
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
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    customBorder: const CircleBorder(),
                    child: SizedBox.square(
                      dimension: 40.w,
                      child: Center(
                        child: AppIcon(AppIcons.x, size: 22.sp, color: theme.textSecondary),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // A very long message scrolls; the button stays in place.
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
            child: SizedBox(
              width: double.infinity,
              child: Text(
                message,
                style: theme.textStyle.copyWith(
                  height: 22 / 15,
                  fontWeight: FontWeight.w400,
                  color: theme.textSecondary,
                ),
              ),
            ),
          ),
        ),
        if (onAction != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: PrimaryButton(
              text: actionLabel,
              height: 52.h,
              decoration: BoxDecoration(color: theme.primary, borderRadius: 14.circular),
              textStyle: theme.textStyle.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w600, color: theme.onPrimary),
              onPressed: () {
                Navigator.pop(context);
                onAction!();
              },
            ),
          ),
        // The bottom gap of the board; without a button the message's own 24 needs only a little more.
        (onAction != null ? 34.h : 10.h).height,
      ],
    );
  }
}
