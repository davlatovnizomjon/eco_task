import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';

/// Empty home page of the client: an 88 px round tinted tile with the orders glyph, "Hozircha faol buyurtma yo‘q", the
/// invitation to place the first order and the outlined "Buyurtma berish" button right under it.
class MainEmptyState extends StatelessWidget {
  /// Opens the order form.
  final VoidCallback onOrder;

  /// Builds the state.
  const MainEmptyState({super.key, required this.onOrder});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88.w,
              height: 88.w,
              decoration: BoxDecoration(color: theme.primaryTint, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: AppIcon(AppIcons.tasks, size: 40.sp, color: theme.primary),
            ),
            18.h.height,
            Text(
              TrWords.coEmptyT.tr(),
              textAlign: TextAlign.center,
              style: theme.textStyle.copyWith(fontSize: 20.sp, height: 26 / 20, fontWeight: FontWeight.w700),
            ),
            12.h.height,
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 280.w),
              child: Text(
                TrWords.coEmptyD2.tr(),
                textAlign: TextAlign.center,
                style: theme.cardSubtitle.copyWith(fontSize: 15.sp, height: 21 / 15, color: theme.textSecondary),
              ),
            ),
            26.h.height,
            // PrimaryButton's container fills the width it is offered; IntrinsicWidth makes it hug its label like the design.
            IntrinsicWidth(
              child: PrimaryButton(
                text: TrWords.coOrderBtn.tr(),
                icon: AppIcons.plus,
                height: 52.h,
                padding: EdgeInsets.symmetric(horizontal: 22.w),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: 14.circular,
                  border: Border.all(color: theme.line),
                ),
                textStyle: theme.textStyle.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w600, color: theme.text),
                onPressed: onOrder,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
