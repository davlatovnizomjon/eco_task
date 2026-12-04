import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/presentation/public/widgets/setting_row.dart';

/// What the paperclip can add to a conversation.
enum AttachChoice {
  /// A new photo from the camera.
  camera,

  /// Photos from the gallery.
  gallery,

  /// A document file.
  document,

  /// The phone's current position.
  location,
}

/// Bottom sheet of the paperclip: camera, gallery, document and "Joylashuv". Resolves to the choice, or null when
/// dismissed.
class AttachSheet extends StatelessWidget {
  /// Builds the sheet; use [show].
  const AttachSheet({super.key});

  /// Opens the sheet.
  static Future<AttachChoice?> show(BuildContext context) =>
      showBottomDialog<AttachChoice>(const AttachSheet(), context);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SettingRow(
          first: true,
          inset: 0,
          icon: AppIcons.camera,
          title: TrWords.flCamera.tr(),
          onTap: () => Navigator.pop(context, AttachChoice.camera),
        ),
        SettingRow(
          inset: 0,
          icon: AppIcons.image,
          title: TrWords.flGallery.tr(),
          onTap: () => Navigator.pop(context, AttachChoice.gallery),
        ),
        SettingRow(
          inset: 0,
          icon: AppIcons.file,
          tone: StatusTone.info,
          title: TrWords.flDocument.tr(),
          onTap: () => Navigator.pop(context, AttachChoice.document),
        ),
        SettingRow(
          inset: 0,
          icon: AppIcons.pin,
          tone: StatusTone.error,
          title: TrWords.chatLocation.tr(),
          onTap: () => Navigator.pop(context, AttachChoice.location),
        ),
      ],
    );
  }
}
