import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// Bottom bar of a conversation (boards 3.1 and 3.10): the paperclip, the rounded message field and one round green
/// button that is the microphone while the field is empty (hold to record) and "send" while it holds text. While
/// recording the field is replaced by a red dot, the clock and "Bekor qilish uchun suring", and the microphone grows into
/// a large haloed circle. Anything in [above] (a reply quote, the edit caption, the offline note) sits over the row.
class ChatInputBar extends StatelessWidget {
  /// Controller of the message field.
  final TextEditingController controller;

  /// True while the field holds text (or a message is being edited): the round button sends.
  final bool canSend;

  /// True while a message is edited: the paperclip is hidden.
  final bool editing;

  /// Seconds recorded so far; null while not recording.
  final int? recordSeconds;

  /// True while the finger is slid far enough to cancel the recording.
  final bool cancelling;

  /// True once the recording was locked by sliding up: it goes on without the finger and ends with the buttons.
  final bool locked;

  /// True while an attachment uploads (a thin progress line shows above the bar).
  final bool uploading;

  /// Widgets drawn over the row (reply quote, edit caption, offline note), top to bottom.
  final List<Widget> above;

  /// Opens the file picker.
  final VoidCallback onAttach;

  /// Sends the typed text.
  final VoidCallback onSend;

  /// Starts a voice note (the round button was pressed and held).
  final VoidCallback onRecordStart;

  /// Reports the drag of the finger from where it pressed while recording (left cancels, up locks).
  final ValueChanged<Offset> onRecordMove;

  /// Ends the voice note (the finger was lifted).
  final VoidCallback onRecordEnd;

  /// Drops a locked recording (the trash button).
  final VoidCallback onRecordDiscard;

  /// Sends a locked recording (the round button).
  final VoidCallback onRecordSend;

  /// Builds the bar.
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.canSend,
    required this.editing,
    required this.recordSeconds,
    required this.cancelling,
    required this.locked,
    required this.uploading,
    required this.onAttach,
    required this.onSend,
    required this.onRecordStart,
    required this.onRecordMove,
    required this.onRecordEnd,
    required this.onRecordDiscard,
    required this.onRecordSend,
    this.above = const [],
  });

  /// Height shared by the field and the buttons, so they sit on one line.
  static const _control = 44;

  /// The clock as `m:ss`.
  String get _clock => '${recordSeconds! ~/ 60}:${(recordSeconds! % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final recording = recordSeconds != null;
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
          for (final w in above)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: w,
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (recording && locked)
                Semantics(
                  button: true,
                  label: TrWords.cCancel.tr(),
                  child: GestureDetector(
                    onTap: onRecordDiscard,
                    child: SizedBox.square(
                      dimension: _control.w,
                      child: Center(
                        child: AppIcon(AppIcons.trash, size: 22.sp, color: theme.red),
                      ),
                    ),
                  ),
                ),
              if (!editing && !recording)
                Semantics(
                  button: true,
                  label: TrWords.coChatAttach.tr(),
                  child: GestureDetector(
                    onTap: onAttach,
                    child: SizedBox.square(
                      dimension: _control.w,
                      child: Center(
                        // The glyph is drawn on a slant; turned back by 45° it stands upright.
                        child: Transform.rotate(
                          angle: -math.pi / 4,
                          child: AppIcon(AppIcons.clip, size: 24.sp, color: theme.grayText),
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: recording
                    ? SizedBox(
                        height: _control.w,
                        child: Row(
                          children: [
                            8.w.width,
                            Container(
                              width: 10.w,
                              height: 10.w,
                              decoration: BoxDecoration(color: theme.red, shape: BoxShape.circle),
                            ),
                            8.w.width,
                            Text(
                              _clock,
                              style: theme.textStyle.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            Expanded(
                              child: locked
                                  ? const SizedBox.shrink()
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        AppIcon(
                                          AppIcons.left,
                                          size: 16.sp,
                                          color: cancelling ? theme.red : theme.grayText,
                                        ),
                                        4.w.width,
                                        Flexible(
                                          child: Text(
                                            TrWords.flSlideCancel.tr(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.cardSubtitle.copyWith(
                                              fontSize: 14.sp,
                                              color: cancelling ? theme.red : theme.grayText,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        constraints: BoxConstraints(minHeight: _control.w),
                        alignment: Alignment.centerLeft,
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: 22.circular,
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
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                          ),
                        ),
                      ),
              ),
              6.w.width,
              Semantics(
                button: true,
                label: (canSend ? TrWords.coChatSend : TrWords.flVoice).tr(),
                child: GestureDetector(
                  onTap: locked ? onRecordSend : (canSend ? onSend : null),
                  onLongPressStart: canSend || locked ? null : (_) => onRecordStart(),
                  onLongPressMoveUpdate: (d) => onRecordMove(d.offsetFromOrigin),
                  onLongPressEnd: (_) => onRecordEnd(),
                  child: SizedBox.square(
                    dimension: _control.w,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        if (recording && !locked)
                          Positioned(
                            right: 0,
                            bottom: 96.w,
                            child: Container(
                              width: 40.w,
                              height: 64.w,
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: 20.circular,
                                border: Border.all(color: theme.line),
                                boxShadow: theme.menuShadow,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: 4.h,
                                children: [
                                  AppIcon(AppIcons.lock, size: 18.sp, color: theme.grayText),
                                  AppIcon(AppIcons.up, size: 14.sp, color: theme.grayText),
                                ],
                              ),
                            ),
                          ),
                        // While recording the circle grows past the slot (and the bar) into a haloed 76 px button.
                        OverflowBox(
                          minWidth: 0,
                          minHeight: 0,
                          maxWidth: 110.w,
                          maxHeight: 110.w,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: (recording ? 76 : _control).w,
                            height: (recording ? 76 : _control).w,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: recording && cancelling ? theme.red : theme.primary,
                              shape: BoxShape.circle,
                              boxShadow: recording
                                  ? [BoxShadow(color: theme.primary.withValues(alpha: 0.16), spreadRadius: 10.w)]
                                  : null,
                            ),
                            child: canSend || locked
                                // Turned to point straight right, then nudged back so the plane sits in the middle.
                                ? Transform.translate(
                                    offset: Offset(-3.5.sp, 0),
                                    child: Transform.rotate(
                                      angle: math.pi / 4,
                                      child: AppIcon(AppIcons.send, size: 20.sp, color: theme.onPrimary),
                                    ),
                                  )
                                : AppIcon(AppIcons.mic, size: (recording ? 30 : 22).sp, color: theme.onPrimary),
                          ),
                        ),
                      ],
                    ),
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
