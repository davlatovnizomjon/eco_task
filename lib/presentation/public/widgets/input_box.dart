import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:eco_task/constants/constants.dart';

import 'app_icon.dart';

/// The app's only text field. It carries the label, the surface, the error
/// outline and the error text, so a feature never hand-rolls a `TextField`
/// and every form expresses invalidity the same way: the outline turns red and
/// the message slides in under the field (and out again) with one animation.
class InputBox extends StatelessWidget {
  /// Controller holding the typed text.
  final TextEditingController? controller;

  /// Fires on every keystroke; forms use it to clear this field's error.
  final ValueChanged<String>? onChanged;

  /// Gray label above the field. Include the unit when the value has one.
  final String? title;

  /// Placeholder inside the field.
  final String hint;

  /// Placeholder color; null keeps the standard gray.
  final Color? hintColor;

  /// Fixed text in front of the typed one (a country code), set off by a thin divider; not part of the controller's text.
  final String? prefixText;

  /// Message under the field; a non-null value also turns the outline red.
  final String? errorText;

  /// Hides the typed characters — used by the password field.
  final bool isPassword;

  /// Keyboard layout to raise.
  final TextInputType inputType;

  /// Formatters applied while typing (phone mask, digits-only).
  final List<TextInputFormatter> inputFormatters;

  /// SVG asset (an `AppIcons` constant) drawn at the start of the field.
  final String? leftIcon;

  /// Trailing widget inside the field, e.g. a reveal-password button.
  final Widget? rightWidget;

  /// Space between [rightWidget] and the field's right edge.
  final double rightGap;

  /// Focus node, so a form can move focus between fields.
  final FocusNode? focusNode;

  /// Minimum visible lines; values above 1 make a multi-line note field.
  final int lines;

  /// True for the denser field of the admin boards: a 12 px label, 14 px text and a 44 px box.
  final bool compact;

  /// Smallest height of the box; null lets the text decide.
  final double? minHeight;

  /// How long the red outline and the error message take to appear or leave.
  static const _errorMotion = Duration(milliseconds: 220);

  /// Builds the field.
  const InputBox({
    super.key,
    this.controller,
    this.onChanged,
    this.title,
    this.hint = '',
    this.prefixText,
    this.hintColor,
    this.errorText,
    this.isPassword = false,
    this.inputType = TextInputType.text,
    this.inputFormatters = const [],
    this.leftIcon,
    this.rightWidget,
    this.rightGap = 10,
    this.focusNode,
    this.lines = 1,
    this.compact = false,
    this.minHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: compact ? theme.fieldLabel.copyWith(fontSize: 12.sp, height: 15 / 12) : theme.fieldLabel,
          ),
          6.h.height,
        ],
        AnimatedContainer(
          duration: _errorMotion,
          constraints: minHeight == null ? null : BoxConstraints(minHeight: minHeight!),
          decoration: BoxDecoration(color: theme.cardColor, borderRadius: 12.circular),
          // The outline is painted on top, so its width never moves the content.
          foregroundDecoration: BoxDecoration(
            borderRadius: 12.circular,
            border: Border.all(color: errorText == null ? theme.line : theme.red, width: errorText == null ? 1 : 1.5),
          ),
          child: Row(
            crossAxisAlignment: lines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              if (leftIcon != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(14.w, lines > 1 ? 15.h : 0, 0, 0),
                  child: AppIcon(leftIcon!, color: theme.grayText),
                )
              else
                (compact ? 15 : 14).w.width,
              if (leftIcon != null) 10.w.width,
              if (prefixText != null) ...[
                Text(prefixText!, style: theme.textStyle.copyWith(fontWeight: FontWeight.w600)),
                12.w.width,
                Container(width: 1, height: 24.h, color: theme.line),
                12.w.width,
              ],
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: lines > 1 ? TextInputType.multiline : inputType,
                  inputFormatters: inputFormatters,
                  obscureText: isPassword,
                  autocorrect: false,
                  minLines: lines,
                  maxLines: isPassword ? 1 : (lines > 1 ? lines + 2 : 1),
                  onChanged: onChanged,
                  cursorColor: theme.primary,
                  style: compact
                      ? theme.textStyle.copyWith(fontSize: 14.sp, height: 20 / 14, fontWeight: FontWeight.w400)
                      : theme.textStyle,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: theme.textStyle.copyWith(
                      fontSize: compact ? 14.sp : null,
                      height: compact ? 20 / 14 : null,
                      fontWeight: FontWeight.w400,
                      color: hintColor ?? theme.grayText,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: compact ? 12.h : 15.h),
                  ),
                ),
              ),
              if (rightWidget != null) ...[rightWidget!, rightGap.w.width] else if (compact) 15.w.width,
            ],
          ),
        ),
        // The space under the field grows and shrinks smoothly while the message fades and slides from under it.
        AnimatedSize(
          duration: _errorMotion,
          curve: Curves.easeOut,
          alignment: Alignment.topLeft,
          child: AnimatedSwitcher(
            duration: _errorMotion,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, -0.4), end: Offset.zero).animate(animation),
                child: child,
              ),
            ),
            layoutBuilder: (current, previous) => Stack(children: [...previous, ?current]),
            child: errorText == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    key: const ValueKey('error'),
                    padding: EdgeInsets.only(top: 6.h, left: 4.w),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        errorText!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.cardSubtitle.copyWith(color: theme.red),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
