import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/presentation/public/dialogs/floating_sheet.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

import '../../../../widgets/sheet_header.dart';

/// "Manzil" sheet: a title with a close button, the whole address in a bordered card with a pin tile and the
/// "Xaritada ochish" button, which opens the map pin (or, without a pin, a search for the address text).
class AddressSheet extends StatelessWidget {
  /// Task whose address is shown.
  final TaskModel task;

  /// Builds the sheet.
  const AddressSheet({super.key, required this.task});

  /// Opens the sheet for [task].
  static Future<void> show(BuildContext context, TaskModel task) =>
      FloatingSheet.show<void>(context, AddressSheet(task: task));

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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(title: TrWords.coAddress.tr(), onClose: () => Navigator.pop(context)),
        Container(
          margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: BoxDecoration(
            borderRadius: 16.circular,
            border: Border.all(color: theme.line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: theme.primaryTint, borderRadius: 10.circular),
                child: AppIcon(AppIcons.pin, size: 18.sp, color: theme.primaryDark),
              ),
              12.w.width,
              Expanded(
                child: Text(
                  task.address,
                  style: theme.textStyle.copyWith(height: 22 / 15, leadingDistribution: TextLeadingDistribution.even),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 34.h),
          child: PrimaryButton(
            text: TrWords.coOpenMap.tr(),
            icon: AppIcons.pin,
            height: 48.h,
            decoration: BoxDecoration(color: theme.primary, borderRadius: 14.circular),
            onPressed: () => _openMap(context),
          ),
        ),
      ],
    );
  }
}
