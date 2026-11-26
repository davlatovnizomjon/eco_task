import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/app_user.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/presentation/public/widgets/user_avatar.dart';

/// Top bar of the client's home page: the person's avatar (opens the menu), "Xayrli kun," over their name, the
/// dispatcher button and the menu button. Sits on a translucent surface closed by a hairline.
class MainHeader extends StatelessWidget {
  /// Signed-in client.
  final AppUser me;

  /// Opens the left menu (avatar and burger).
  final VoidCallback onMenu;

  /// Opens the dispatcher sheet.
  final VoidCallback onDispatcher;

  /// Builds the bar.
  const MainHeader({super.key, required this.me, required this.onMenu, required this.onDispatcher});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, MediaQuery.of(context).padding.top + 8.h, 12.w, 12.h),
      decoration: BoxDecoration(
        color: theme.cardColor.withValues(alpha: 0.92),
        border: Border(bottom: BorderSide(color: theme.line, width: 0.5)),
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: TrWords.coMenuProfile.tr(),
            child: GestureDetector(
              onTap: onMenu,
              child: UserAvatar(me.ref, size: 44.w),
            ),
          ),
          12.w.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(TrWords.coGreet.tr(), style: theme.cardSubtitle),
                2.h.height,
                Text(
                  me.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(fontSize: 18.sp, height: 22 / 18, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: TrWords.coDispA11y.tr(),
            child: HeaderAction(icon: AppIcons.headset, onTap: onDispatcher),
          ),
          Semantics(
            button: true,
            label: TrWords.coMenuA11y.tr(),
            child: HeaderAction(icon: AppIcons.burger, onTap: onMenu),
          ),
        ],
      ),
    );
  }
}
