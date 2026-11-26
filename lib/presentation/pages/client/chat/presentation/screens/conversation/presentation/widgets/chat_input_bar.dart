import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// Bottom bar of the order chat: the paperclip (adds photos), the rounded message field and the green send button.
/// The send button is active only while the field holds text. The bar clears the keyboard and the home indicator.
class ChatInputBar extends StatelessWidget {
  /// Controller of the message field.
  final TextEditingController controller;

  /// True while the field holds text.
  final bool canSend;

  /// True while an attachment uploads (a thin progress line shows above the bar).
  final bool uploading;

  /// Opens the photo picker.
  final VoidCallback onAttach;

  /// Sends the typed text.
  final VoidCallback onSend;

  /// Builds the bar.
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.canSend,
    required this.uploading,
    required this.onAttach,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 8.h + ScreenSize.bottomInset(context)),
      decoration: BoxDecoration(
        color: theme.cardColor.withValues(alpha: 0.92),
        border: Border(top: BorderSide(color: theme.line, width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (uploading)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: LinearProgressIndicator(minHeight: 2, color: theme.primary, backgroundColor: theme.line),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Semantics(
                button: true,
                label: TrWords.coChatAttach.tr(),
                child: GestureDetector(
                  onTap: onAttach,
                  child: SizedBox(
                    width: 40.w,
                    height: 40.w,
                    child: Center(child: AppIcon(AppIcons.clip, size: 24.sp, color: theme.grayText)),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  constraints: BoxConstraints(minHeight: 40.h),
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: 20.circular,
                    border: Border.all(color: theme.line),
                  ),
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 5,
                    cursorColor: theme.primary,
                    style: theme.textStyle.copyWith(fontWeight: FontWeight.w400),
                    decoration: InputDecoration(
                      hintText: TrWords.coChatWrite.tr(),
                      hintStyle: theme.textStyle.copyWith(fontWeight: FontWeight.w400, color: theme.grayText),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              6.w.width,
              Semantics(
                button: true,
                label: TrWords.coChatSend.tr(),
                child: GestureDetector(
                  onTap: canSend ? onSend : null,
                  child: Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: canSend ? theme.primary : theme.primary.withValues(alpha: 0.4),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(AppIcons.send, size: 20.sp, color: theme.onPrimary),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
