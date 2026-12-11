import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

/// Header of the admin's home page (design `.hero.ih`): the menu button, the "Vazifalar" title, the notification bell with
/// its unread badge and the "new task" plus, on a translucent surface with a hairline underneath.
class AdminHomeHeader extends StatelessWidget {
  /// True once the list has scrolled: the header then casts a soft shadow (board 1.2).
  final bool elevated;

  /// Builds the header.
  const AdminHomeHeader({super.key, this.elevated = false});

  @override
  Widget build(BuildContext context) {
    final unread = RepositoryProvider.of<NotificationsRepository>(context).unread;
    return Container(
      padding: EdgeInsets.fromLTRB(6.w, MediaQuery.of(context).padding.top + 8.h, 2.w, 12.h),
      decoration: BoxDecoration(
        color: theme.cardColor.withValues(alpha: 0.92),
        border: Border(bottom: BorderSide(color: theme.line, width: 0.5)),
        boxShadow: elevated
            ? [
                BoxShadow(offset: const Offset(0, 1), color: theme.line),
                BoxShadow(offset: const Offset(0, 4), blurRadius: 12, color: const Color(0x0F0F2819)),
              ]
            : null,
      ),
      child: SizedBox(
        height: 44.h,
        child: Row(
          children: [
            _Action(
              icon: AppIcons.burger,
              label: TrWords.coMenuA11y.tr(),
              onTap: () => Scaffold.of(context).openDrawer(),
            ),
            2.w.width,
            Expanded(
              child: Text(
                TrWords.tasksTitle.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textStyle.copyWith(
                  fontSize: 20.sp,
                  height: 26 / 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            ValueListenableBuilder<int>(
              valueListenable: unread,
              builder: (context, count, _) => _Action(
                icon: AppIcons.bell,
                label: TrWords.coMenuNotifs.tr(),
                badge: count,
                onTap: () => context.push(Routes.notifications.path),
              ),
            ),
            _Action(
              icon: AppIcons.plus,
              label: TrWords.admAddA11y.tr(),
              onTap: () => context.push(Routes.taskNew.path),
            ),
          ],
        ),
      ),
    );
  }
}

/// One 44 px header button: a 24 px glyph in the text color with an optional red count badge at its top right.
class _Action extends StatelessWidget {
  /// SVG asset of the glyph.
  final String icon;

  /// Screen-reader name.
  final String label;

  /// Unread count; the badge is hidden when 0.
  final int badge;

  /// Tap handler.
  final VoidCallback onTap;

  /// Builds the button.
  const _Action({required this.icon, required this.label, required this.onTap, this.badge = 0});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44.w,
            height: 44.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppIcon(icon, size: 24.sp, color: theme.text),
                if (badge > 0)
                  Positioned(
                    top: 5.h,
                    right: 3.w,
                    child: Container(
                      constraints: BoxConstraints(minWidth: 16.w),
                      height: 16.w,
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.red,
                        borderRadius: 8.circular,
                        border: Border.all(color: theme.cardColor, width: 2),
                      ),
                      child: Text(
                        badge > 99 ? '99+' : '$badge',
                        style: theme.textStyle.copyWith(
                          fontSize: 10.sp,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFFFFFFF),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
