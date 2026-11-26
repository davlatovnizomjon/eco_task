import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// The one error state of the sheet (any failure): a 64 px red tile with the alert glyph, "Ma’lumot yuklanmadi", a short
/// hint and a 44 px green "Qayta urinish" button.
class DispatcherError extends StatelessWidget {
  /// Requests the contacts again.
  final VoidCallback onRetry;

  /// Builds the state.
  const DispatcherError({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 8.h),
        child: Column(
          children: [
            Container(
              width: 64.w,
              height: 64.w,
              decoration: BoxDecoration(
                color: theme.redBg,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: theme.red.withValues(alpha: 0.22),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                    spreadRadius: -6,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: AppIcon(AppIcons.alert, size: 30.sp, color: theme.red),
            ),
            12.h.height,
            Text(
              TrWords.errSheetT.tr(),
              textAlign: TextAlign.center,
              style: theme.textStyle.copyWith(fontSize: 17.sp, height: 22 / 17, fontWeight: FontWeight.w700),
            ),
            4.h.height,
            Text(
              TrWords.errSheetD.tr(),
              textAlign: TextAlign.center,
              style: theme.cardSubtitle.copyWith(fontSize: 14.sp, height: 20 / 14, color: theme.grayText),
            ),
            16.h.height,
            IntrinsicWidth(
              child: PrimaryButton(
                text: TrWords.cRetry.tr(),
                icon: AppIcons.refresh,
                height: 44.h,
                padding: EdgeInsets.symmetric(horizontal: 22.w),
                decoration: BoxDecoration(color: theme.primary, borderRadius: 14.circular),
                textStyle: theme.textStyle.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: theme.onPrimary,
                ),
                onPressed: onRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
