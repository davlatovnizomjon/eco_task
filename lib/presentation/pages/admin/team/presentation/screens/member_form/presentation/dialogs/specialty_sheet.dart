import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/specialties.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/select_mark.dart';

/// "Mutaxassislik" sheet (board 5.16): a title with a close X and one radio row per specialty. Resolves to the picked
/// specialty, or null when dismissed.
class SpecialtySheet extends StatelessWidget {
  /// The specialty chosen now; its row is marked.
  final String current;

  /// Builds the sheet; use [show].
  const SpecialtySheet({super.key, required this.current});

  /// Opens the sheet.
  static Future<String?> show(BuildContext context, {required String current}) =>
      showBottomDialog<String>(SpecialtySheet(current: current), context);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                TrWords.csSpecialty.tr(),
                style: theme.textStyle.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700),
              ),
            ),
            Semantics(
              button: true,
              label: TrWords.coSheetClose.tr(),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  customBorder: const CircleBorder(),
                  child: SizedBox.square(
                    dimension: 40.w,
                    child: Center(
                      child: AppIcon(AppIcons.x, size: 22.sp, color: theme.textSecondary),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        4.h.height,
        for (final (i, name) in Specialties.all.indexed)
          InkWell(
            onTap: () => Navigator.pop(context, name),
            child: Container(
              height: 52.h,
              decoration: BoxDecoration(
                border: i == 0 ? null : Border(top: BorderSide(color: theme.line, width: 0.5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: theme.textStyle.copyWith(
                        fontSize: 16.sp,
                        fontWeight: name == current ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                  SelectMark(shape: SelectShape.circle, on: name == current),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
