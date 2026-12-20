import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/toast_kind.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// The app's toast, per the "Toast xabarlari" board: a compact bordered surface with a soft shadow, an optional glyph
/// and one message of at most two lines. It is shown through `showToast` in `toast_helpers.dart`, which hides it.
class AppToast extends StatelessWidget {
  /// The sentence shown.
  final String message;

  /// Decides the glyph.
  final ToastKind kind;

  /// Builds the toast.
  const AppToast(this.message, {super.key, this.kind = ToastKind.neutral});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: 340.w, minHeight: 40.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: 16.circular,
        border: Border.all(color: theme.line),
        boxShadow: theme.toastShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (kind != ToastKind.neutral) ...[
            AppIcon(
              kind == ToastKind.success ? AppIcons.checkc : AppIcons.xc,
              color: kind == ToastKind.success ? theme.primary : theme.red,
              size: 18.sp,
            ),
            8.w.width,
          ],
          Flexible(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textStyle.copyWith(fontSize: 14.sp, height: 20 / 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
