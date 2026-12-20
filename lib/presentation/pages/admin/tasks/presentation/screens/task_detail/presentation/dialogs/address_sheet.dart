import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// "Manzil" sheet: a title with a close button, the whole address in a bordered card with a pin tile and the
/// "Xaritada ochish" button, which opens the map pin (or, without a pin, a search for the address text).
class AddressSheet extends StatelessWidget {
  /// Task whose address is shown.
  final TaskModel task;

  /// Builds the sheet.
  const AddressSheet({super.key, required this.task});

  /// Opens the sheet for [task].
  static Future<void> show(BuildContext context, TaskModel task) =>
      showBottomDialog<void>(AddressSheet(task: task), context);

  /// Opens the maps app on the pin, or on a search for the address, and closes the sheet.
  Future<void> _openMap(BuildContext context) async {
    Navigator.pop(context);
    final query = task.latitude != null && task.longitude != null
        ? '${task.latitude},${task.longitude}'
        : Uri.encodeComponent(task.address);
    await launchUrl(
      Uri.parse('https://www.google.com/maps/search/?api=1&query=$query'),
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
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: BoxDecoration(
            borderRadius: 16.circular,
            border: Border.all(color: theme.line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcon.tile(AppIcons.pin, tone: StatusTone.primary, size: 36),
              12.w.width,
              Expanded(
                child: Text(
                  task.address,
                  style: theme.textStyle.copyWith(fontSize: 16.sp, height: 24 / 16, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
        16.h.height,
        PrimaryButton(
          text: TrWords.coOpenMap.tr(),
          icon: AppIcons.pin,
          height: 52.h,
          onPressed: () => _openMap(context),
        ),
        8.h.height,
      ],
    );
  }
}
