import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';

import '../app_icon.dart';

import '../app_loader.dart';

import 'user_avatar.dart';

/// The "edit" state of the avatar: the 96 px [UserAvatar] with the round green camera badge (34 px, ringed in the page
/// color) at its bottom right corner. The badge and the picture itself ask for a new photo ([onTap]); while it uploads a
/// spinner covers the circle and taps are ignored.
class EditableAvatar extends StatelessWidget {
  /// The person drawn.
  final UserRef user;

  /// True while a new photo is being uploaded.
  final bool uploading;

  /// Screen-reader name of the camera button.
  final String label;

  /// Asks for a new photo.
  final VoidCallback onTap;

  /// Builds the avatar.
  const EditableAvatar(this.user, {super.key, required this.label, required this.onTap, this.uploading = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          UserAvatar(user, size: 96.w),
          // The circle itself is tappable too; its splash is clipped to the picture.
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: uploading ? null : onTap, customBorder: const CircleBorder()),
            ),
          ),
          if (uploading)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: theme.background.withValues(alpha: 0.6), shape: BoxShape.circle),
                  child: AppLoader(size: 28.w, color: theme.primary),
                ),
              ),
            ),
          Positioned(
            right: -2.w,
            bottom: -2.w,
            // The ring is outside the Material, so the splash stays inside the green badge.
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: theme.background, spreadRadius: 3)],
              ),
              child: Semantics(
                button: true,
                label: label,
                child: Material(
                  color: theme.primary,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: uploading ? null : onTap,
                    hoverColor: theme.onPrimary.withValues(alpha: 0.12),
                    highlightColor: theme.onPrimary.withValues(alpha: 0.16),
                    splashColor: theme.onPrimary.withValues(alpha: 0.28),
                    child: SizedBox.square(
                      dimension: 34.w,
                      child: Center(
                        child: AppIcon(AppIcons.camera, size: 18.sp, color: theme.onPrimary),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
