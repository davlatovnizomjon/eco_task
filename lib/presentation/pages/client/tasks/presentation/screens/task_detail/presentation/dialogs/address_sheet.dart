import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';

/// "Manzil" sheet: a title with a close button, the whole address of an order and, when the client pinned it on the map, a button that opens the
/// pin in the maps app.
class AddressSheet extends StatelessWidget {
  /// Order whose address is shown.
  final TaskModel task;

  /// Builds the sheet.
  const AddressSheet({super.key, required this.task});

  /// Opens the sheet for [task].
  static Future<void> show(BuildContext context, TaskModel task) =>
      showBottomDialog<void>(AddressSheet(task: task), context);

  /// True when the order carries a map pin.
  bool get _pinned => task.latitude != null && task.longitude != null;

  /// Opens the pin in the maps app and closes the sheet.
  Future<void> _openMap(BuildContext context) async {
    Navigator.pop(context);
    await launchUrl(
      Uri.parse('https://www.google.com/maps/search/?api=1&query=${task.latitude},${task.longitude}'),
      mode: LaunchMode.externalApplication,
    );
  }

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
                TrWords.coAddress.tr(),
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
        10.h.height,
        Text(
          task.address,
          style: theme.textStyle.copyWith(height: 22 / 15, fontWeight: FontWeight.w500),
        ),
        if (_pinned) ...[
          18.h.height,
          PrimaryButton(
            text: TrWords.coOpenMap.tr(),
            icon: AppIcons.pin,
            height: 52.h,
            onPressed: () => _openMap(context),
          ),
        ],
        8.h.height,
      ],
    );
  }
}
