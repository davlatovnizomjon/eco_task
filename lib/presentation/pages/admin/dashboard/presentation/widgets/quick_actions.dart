import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/shimmer_box.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

/// "Tezkor amallar": new task, the employees list and the clients list as three equal tiles.
class QuickActions extends StatelessWidget {
  /// Number of staff accounts; null while it loads.
  final int? staff;

  /// Number of client accounts; null while it loads.
  final int? clients;

  /// Builds the row.
  const QuickActions({super.key, required this.staff, required this.clients});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8.w,
        children: [
          Expanded(
            child: _Action(
              icon: AppIcons.plus,
              tone: StatusTone.primary,
              title: TrWords.admQuickNew.tr(),
              subtitle: TrWords.admQuickNewD.tr(),
              primary: true,
              onTap: () => context.push(Routes.taskNew.path),
            ),
          ),
          Expanded(
            child: _Action(
              icon: AppIcons.users,
              tone: StatusTone.info,
              title: TrWords.admStaff.tr(),
              subtitle: staff == null ? null : TrWords.admCountN.tr(args: ['$staff']),
              onTap: () => context.push(Routes.team.path),
            ),
          ),
          Expanded(
            child: _Action(
              icon: AppIcons.user,
              tone: StatusTone.warn,
              title: TrWords.admClients.tr(),
              subtitle: clients == null ? null : TrWords.admCountN.tr(args: ['$clients']),
              onTap: () => context.push(Routes.clients.path),
            ),
          ),
        ],
      ),
    );
  }
}

/// One quick action tile; the [primary] one is tinted and has a filled glyph.
class _Action extends StatelessWidget {
  /// Glyph asset.
  final String icon;

  /// Color family of the glyph tile.
  final StatusTone tone;

  /// Headline.
  final String title;

  /// Line under the headline; null shows a shimmer while the value loads.
  final String? subtitle;

  /// Whether this is the highlighted action.
  final bool primary;

  /// Tap handler.
  final VoidCallback onTap;

  /// Builds the tile.
  const _Action({
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: primary ? theme.primaryTint : theme.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: 16.circular,
        side: BorderSide(color: primary ? theme.primary.withValues(alpha: 0.25) : theme.line),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: 12.w.all,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              primary
                  ? Container(
                      width: 36.w,
                      height: 36.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: theme.primary, borderRadius: 11.circular),
                      child: AppIcon(icon, size: 18.sp, color: theme.onPrimary),
                    )
                  : AppIcon.tile(icon, tone: tone, size: 36),
              10.h.height,
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  style: theme.textStyle.copyWith(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
                ),
              ),
              if (subtitle == null)
                Padding(
                  padding: EdgeInsets.only(top: 3.h),
                  child: ShimmerBox(width: 36, height: 12),
                )
              else
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: theme.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
