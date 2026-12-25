import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// A labelled 48 px row of the task form that opens a sheet: something in front, the chosen value and a chevron.
class PickerField extends StatelessWidget {
  /// Label above the row.
  final String label;

  /// Glyph or avatars in front of the value.
  final Widget leading;

  /// True when [leading] is a row of avatars, which stand closer to the edge and to the value than a glyph.
  final bool avatars;

  /// The chosen value; blank when nothing is chosen.
  final String text;

  /// Gray text shown when [text] is blank.
  final String hint;

  /// Problem shown in red under the row; null when there is none.
  final String? error;

  /// Opens the sheet; null while the form is being sent.
  final VoidCallback? onTap;

  /// Builds the row.
  const PickerField({
    super.key,
    required this.label,
    required this.leading,
    this.avatars = false,
    required this.text,
    required this.hint,
    this.error,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.fieldLabel.copyWith(fontSize: 12.sp, height: 15 / 12),
        ),
        6.h.height,
        Material(
          color: theme.cardColor,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: 12.circular,
            side: BorderSide(color: error == null ? theme.line : theme.red, width: error == null ? 1 : 1.5),
          ),
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: BoxConstraints(minHeight: 48.h),
              padding: EdgeInsets.fromLTRB((avatars ? 11 : 15).w, 7.h, 13.w, 7.h),
              child: Row(
                children: [
                  leading,
                  (avatars ? 10 : 12).w.width,
                  Expanded(
                    child: Text(
                      text.isEmpty ? hint : text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textStyle.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: text.isEmpty ? theme.grayText : theme.text,
                      ),
                    ),
                  ),
                  (avatars ? 10 : 12).w.width,
                  AppIcon(AppIcons.right, size: 18.sp, color: theme.grayText),
                ],
              ),
            ),
          ),
        ),
        if (error != null) ...[4.h.height, Text(error!, style: theme.cardSubtitle.copyWith(color: theme.red))],
      ],
    );
  }
}
