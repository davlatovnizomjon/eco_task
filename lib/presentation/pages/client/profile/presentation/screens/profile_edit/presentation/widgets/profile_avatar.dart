import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/app_user.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/user_avatar.dart';

/// The 96 px avatar of the profile page with the round green camera badge (34 px, ringed in the page color) at its bottom
/// right corner, the "change photo" handle of the design. The badge is drawn but changing the photo is not available yet:
/// the backend stores the picture as a public address, which an uploaded file does not have.
class ProfileAvatar extends StatelessWidget {
  /// Signed-in client.
  final AppUser me;

  /// Builds the avatar.
  const ProfileAvatar({super.key, required this.me});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          UserAvatar(me.ref, size: 96.w),
          Positioned(
            right: -2.w,
            bottom: -2.w,
            child: Container(
              width: 34.w,
              height: 34.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.primary,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: theme.background, spreadRadius: 3)],
              ),
              child: AppIcon(AppIcons.camera, size: 18.sp, color: theme.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
