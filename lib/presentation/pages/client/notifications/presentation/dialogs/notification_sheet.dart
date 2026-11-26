import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';

/// Bottom sheet with one notification in full: a tinted tile, the title, when it arrived and the whole message, plus an
/// action button when the entry points at something to do next ("Buyurtmaga o‘tish", "Buyurtma berish").
class NotificationSheet extends StatelessWidget {
  /// SVG asset of the tile glyph.
  final String icon;

  /// Color family of the tile.
  final StatusTone tone;

  /// Bold title.
  final String title;

  /// Relative time written under the title.
  final String time;

  /// Whole message.
  final String message;

  /// Label of the action button; the button is hidden when [onAction] is null.
  final String actionLabel;

  /// What the action button does after the sheet closes; null hides the button.
  final VoidCallback? onAction;

  /// Builds the sheet.
  const NotificationSheet({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.time,
    required this.message,
    this.actionLabel = '',
    this.onAction,
  });

  /// Opens the sheet for an entry.
  static Future<void> show(
    BuildContext context, {
    required String icon,
    required StatusTone tone,
    required String title,
    required String time,
    required String message,
    String actionLabel = '',
    VoidCallback? onAction,
  }) => showBottomDialog<void>(
    NotificationSheet(
      icon: icon,
      tone: tone,
      title: title,
      time: time,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
    context,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppIcon.tile(icon, tone: tone, size: 40),
            12.w.width,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textStyle.copyWith(fontSize: 18.sp, height: 24 / 18, fontWeight: FontWeight.w700),
                  ),
                  Text(time, style: theme.cardSubtitle),
                ],
              ),
            ),
            Semantics(
              button: true,
              label: TrWords.coSheetClose.tr(),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: SizedBox(
                  width: 40.w,
                  height: 40.w,
                  child: Center(
                    child: AppIcon(AppIcons.x, size: 22.sp, color: theme.grayText),
                  ),
                ),
              ),
            ),
          ],
        ),
        12.h.height,
        Text(
          message,
          style: theme.textStyle.copyWith(height: 22 / 15, fontWeight: FontWeight.w400, color: theme.textSecondary),
        ),
        if (onAction != null) ...[
          18.h.height,
          PrimaryButton(
            text: actionLabel,
            height: 52.h,
            onPressed: () {
              Navigator.pop(context);
              onAction!();
            },
          ),
        ],
        8.h.height,
      ],
    );
  }
}
