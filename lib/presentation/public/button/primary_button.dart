import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/app_loader.dart';

/// The app's only button. Every call site uses this widget or one of its factory variants — a hand-rolled
/// `Container`/`ElevatedButton` is banned. The surface is a `Material` under an `InkWell`, so pressing shows the standard
/// splash and highlight and hovering with a pointer shows the hover tint; the button never changes size when pressed.
/// A null [onPressed] renders it disabled, the same for every variant ("Tugmalar" board): a gray fill with a gray
/// label and no border. While [isLoading] it shows a spinner before the label and ignores taps.
class PrimaryButton extends StatelessWidget {
  /// Label rendered in the middle of the button.
  final String text;

  /// Tap handler; a null handler renders the button disabled.
  final VoidCallback? onPressed;

  /// Full surface override (fill, corners, border); defaults to the filled brand surface with 12 px corners.
  final BoxDecoration? decoration;

  /// Label style override; defaults to the on-primary label.
  final TextStyle? textStyle;

  /// Space around the button.
  final EdgeInsets margin;

  /// Space inside the button, around its row of children.
  final EdgeInsets? padding;

  /// While true a spinner precedes the label, the icons are dropped and taps are ignored.
  final bool isLoading;

  /// False to show only the spinner (no label, no icons) while [isLoading]; true keeps the label next to it.
  final bool showLabelWhileLoading;

  /// Label shown instead of [text] while [isLoading]; [text] stays when null.
  final String? loadingText;

  /// SVG asset (an `AppIcons` constant) drawn before the label.
  final String? icon;

  /// SVG asset drawn after the label (an arrow, for instance); omitted when null and while loading.
  final String? trailingIcon;

  /// Fixed height; defaults to the standard 50.h control height.
  final double? height;

  /// How many lines [text] may wrap to before it is ellipsized.
  final int maxLines;

  /// Builds the default filled brand button.
  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.decoration,
    this.textStyle,
    this.margin = EdgeInsets.zero,
    this.padding,
    this.isLoading = false,
    this.showLabelWhileLoading = true,
    this.loadingText,
    this.icon,
    this.trailingIcon,
    this.height,
    this.maxLines = 1,
  });

  /// Outlined secondary variant — the harmless choice in a confirm dialog.
  factory PrimaryButton.unActive({
    required String text,
    VoidCallback? onPressed,
    String? icon,
    EdgeInsets margin = EdgeInsets.zero,
    int maxLines = 1,
    double? height,
  }) => PrimaryButton(
    text: text,
    onPressed: onPressed,
    icon: icon,
    margin: margin,
    maxLines: maxLines,
    height: height,
    decoration: BoxDecoration(
      color: theme.cardColor,
      borderRadius: 12.circular,
      border: Border.all(color: theme.line),
    ),
    textStyle: theme.textStyle.copyWith(color: theme.text, fontWeight: FontWeight.w600),
  );

  /// Destructive variant (tinted red) — reject, cancel, logout.
  factory PrimaryButton.danger({
    required String text,
    VoidCallback? onPressed,
    String? icon,
    EdgeInsets margin = EdgeInsets.zero,
    bool isLoading = false,
    double? height,
  }) => PrimaryButton(
    text: text,
    onPressed: onPressed,
    icon: icon,
    margin: margin,
    isLoading: isLoading,
    height: height,
    decoration: BoxDecoration(color: theme.redBg, borderRadius: 12.circular),
    textStyle: theme.textStyle.copyWith(color: theme.red, fontWeight: FontWeight.w600),
  );

  /// Text-only variant that carries the brand color — secondary links.
  factory PrimaryButton.ghost({required String text, VoidCallback? onPressed, String? icon, double? height}) =>
      PrimaryButton(
        text: text,
        onPressed: onPressed,
        icon: icon,
        height: height ?? 36.h,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: const BoxDecoration(),
        textStyle: theme.textStyle.copyWith(fontSize: 14.sp, color: theme.primary, fontWeight: FontWeight.w600),
      );

  /// Compact filled variant (36.h) for buttons inside cards and app bars.
  factory PrimaryButton.compact({required String text, VoidCallback? onPressed, String? icon}) => PrimaryButton(
    text: text,
    onPressed: onPressed,
    icon: icon,
    height: 36.h,
    padding: EdgeInsets.symmetric(horizontal: 12.w),
    textStyle: theme.textStyle.copyWith(fontSize: 14.sp, color: theme.onPrimary, fontWeight: FontWeight.w600),
  );

  @override
  Widget build(BuildContext context) {
    var style = textStyle ?? theme.textStyle.copyWith(fontWeight: FontWeight.w600, color: theme.onPrimary);
    var surface = decoration ?? BoxDecoration(color: theme.primary, borderRadius: 12.circular);

    /// True while the button cannot be pressed (a spinning button is busy, not disabled).
    final disabled = onPressed == null && !isLoading;

    if (disabled) {
      surface = BoxDecoration(color: theme.line, borderRadius: surface.borderRadius ?? 12.circular);
      style = style.copyWith(color: theme.dark ? const Color(0xFFFFFFFF).withValues(alpha: 0.6) : theme.grayText);
    }
    final border = surface.border is Border ? (surface.border! as Border).top : BorderSide.none;
    return Padding(
      padding: margin,
      // The Material carries the fill, so the InkWell's splash and hover/press highlight are painted on top of it.
      child: Material(
        color: surface.color ?? Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: surface.borderRadius ?? BorderRadius.zero, side: border),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          child: Container(
            height: height ?? 50.h,
            alignment: Alignment.center,
            padding: padding ?? EdgeInsets.symmetric(horizontal: 14.w),
            // The platform spinner (iOS wheel, Android ring). When the label is hidden while loading, the row keeps its
            // size (invisible) and the spinner sits on top, so the button never shrinks.
            child: Stack(
              alignment: Alignment.center,
              children: [
                Visibility(
                  visible: !(isLoading && !showLabelWhileLoading),
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isLoading) ...[
                        AppLoader(size: 20.w, color: style.color ?? theme.onPrimary),
                        8.w.width,
                      ] else if (icon != null) ...[
                        AppIcon(icon!, size: 18.sp, color: style.color),
                        8.w.width,
                      ],
                      // Flexible only kicks in when the label does not fit, so short labels stay centred instead of
                      // stretching the row.
                      Flexible(
                        child: Text(
                          isLoading ? (loadingText ?? text) : text,
                          textAlign: TextAlign.center,
                          maxLines: maxLines,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ),
                      if (!isLoading && trailingIcon != null) ...[
                        8.w.width,
                        AppIcon(trailingIcon!, size: 18.sp, color: style.color),
                      ],
                    ],
                  ),
                ),
                if (isLoading && !showLabelWhileLoading) AppLoader(size: 20.w, color: style.color ?? theme.onPrimary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
