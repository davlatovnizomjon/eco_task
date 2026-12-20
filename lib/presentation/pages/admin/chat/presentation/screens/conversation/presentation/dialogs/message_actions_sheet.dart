import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// What a long press on a message can do; the room turns each into an event.
enum MessageAction {
  /// Answer the message ("Javob berish").
  reply,

  /// Copy the text to the clipboard.
  copy,

  /// Edit the text (own messages).
  edit,

  /// Pin or unpin the message.
  pin,

  /// Delete the message (own, or any for staff).
  delete,
}

/// Menu opened by a long press on a message (board 3.3): the screen blurs and dims, the pressed message stays in view
/// and a panel under it lists reply, copy, pin / unpin, edit (own) and delete. Resolves to the choice, or null when
/// dismissed.
class MessageActionsSheet extends StatelessWidget {
  /// The pressed message drawn as it is in the thread.
  final Widget preview;

  /// True when the message is the signed-in person's (it and the panel sit at the right).
  final bool mine;

  /// True when the caller wrote the message (enables edit).
  final bool canEdit;

  /// True when the caller may delete it.
  final bool canDelete;

  /// True when this very message is the pinned one (the action reads "unpin").
  final bool pinned;

  /// Builds the overlay; use [show].
  const MessageActionsSheet({
    super.key,
    required this.preview,
    required this.mine,
    required this.canEdit,
    required this.canDelete,
    required this.pinned,
  });

  /// Opens the menu; copying is handled here (clipboard) and still reported as the choice.
  static Future<MessageAction?> show(
    BuildContext context, {
    required Widget preview,
    required String text,
    required bool mine,
    required bool canEdit,
    required bool canDelete,
    required bool pinned,
  }) async {
    /// What the person picked; null when the menu was dismissed.
    final choice = await showGeneralDialog<MessageAction>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: const Color(0x590A140E),
      transitionDuration: const Duration(milliseconds: 140),
      pageBuilder: (_, _, _) =>
          MessageActionsSheet(preview: preview, mine: mine, canEdit: canEdit, canDelete: canDelete, pinned: pinned),
      transitionBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
    );
    if (choice == MessageAction.copy) await Clipboard.setData(ClipboardData(text: text));
    return choice;
  }

  @override
  Widget build(BuildContext context) {
    /// One action row: glyph, label, red when destructive.
    Widget row(int i, MessageAction action, String icon, String label, {bool danger = false}) => InkWell(
      onTap: () => Navigator.pop(context, action),
      child: Container(
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          border: i == 0 ? null : Border(top: BorderSide(color: theme.line, width: 0.5)),
        ),
        child: Row(
          children: [
            AppIcon(icon, size: 20.sp, color: danger ? theme.red : theme.text),
            14.w.width,
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textStyle.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: danger ? theme.red : theme.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final rows = [
      (MessageAction.reply, AppIcons.reply, TrWords.ch2Reply.tr(), false),
      (MessageAction.copy, AppIcons.copy, TrWords.ch2Copy.tr(), false),
      (MessageAction.pin, AppIcons.pushpin, (pinned ? TrWords.ch2Unpin : TrWords.ch2Pin).tr(), false),
      if (canEdit) (MessageAction.edit, AppIcons.edit, TrWords.ch2Edit.tr(), false),
      if (canDelete) (MessageAction.delete, AppIcons.trash, TrWords.ch2Delete.tr(), true),
    ];
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                preview,
                10.h.height,
                Container(
                  width: 220.w,
                  decoration: BoxDecoration(borderRadius: 14.circular, boxShadow: theme.menuShadow),
                  child: ClipRRect(
                    borderRadius: 14.circular,
                    // The surface is a Material so the rows' press effect is painted over it.
                    child: Material(
                      color: theme.cardColor,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (i, (action, icon, label, danger)) in rows.indexed)
                            row(i, action, icon, label, danger: danger),
                        ],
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
