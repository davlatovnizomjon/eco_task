import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/task_status.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/shimmer_box.dart';

/// The status groups of the admin task list, in menu order.
enum TaskGroup {
  /// Every task.
  all(TrWords.admAll, AppIcons.list, {}),

  /// Client orders waiting for confirmation.
  review(TrWords.stRev, AppIcons.eye, {TaskStatus.rev}),

  /// Not started.
  fresh(TrWords.admFNew, AppIcons.newIcon, {TaskStatus.fresh}),

  /// Being worked on.
  prog(TrWords.admFProg, AppIcons.prog, {TaskStatus.prog}),

  /// Completed.
  done(TrWords.admFDone, AppIcons.checkc, {TaskStatus.done}),

  /// Canceled or failed.
  canceled(TrWords.admFCanc, AppIcons.xc, {TaskStatus.canc, TaskStatus.fail});

  const TaskGroup(this.labelKey, this.icon, this.statuses);

  /// Translation key of the name.
  final String labelKey;

  /// Glyph in the menu.
  final String icon;

  /// Statuses the group keeps; empty keeps all.
  final Set<TaskStatus> statuses;

  /// The group a query with [statuses] shows.
  static TaskGroup of(Set<TaskStatus> statuses) => values.firstWhere(
    (g) => g.statuses.length == statuses.length && g.statuses.containsAll(statuses),
    orElse: () => TaskGroup.all,
  );

  /// Color of the menu glyph.
  Color get color => switch (this) {
    TaskGroup.prog => theme.info,
    TaskGroup.done => theme.primary,
    TaskGroup.canceled => theme.red,
    _ => theme.textSecondary,
  };
}

/// The list's title: the chosen status group, the number of matching tasks and a chevron; opens the group menu below.
class StatusFilterMenu extends StatelessWidget {
  /// Group shown now.
  final TaskGroup selected;

  /// Number of tasks it holds; null while the list loads (a shimmering pill is drawn instead).
  final int? total;

  /// Called with the picked group.
  final ValueChanged<TaskGroup> onSelected;

  /// Builds the title.
  const StatusFilterMenu({super.key, required this.selected, required this.total, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<TaskGroup>(
      tooltip: TrWords.admFilterA11y.tr(),
      position: PopupMenuPosition.under,
      color: theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: 16.circular,
        side: BorderSide(color: theme.line),
      ),
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final group in TaskGroup.values)
          PopupMenuItem(
            value: group,
            child: Row(
              children: [
                AppIcon(group.icon, size: 20.sp, color: group.color),
                10.w.width,
                SizedBox(
                  width: 130.w,
                  child: Text(group.labelKey.tr(), style: theme.textStyle),
                ),
                if (group == selected) AppIcon(AppIcons.check, size: 18.sp, color: theme.primary),
              ],
            ),
          ),
      ],
      child: SizedBox(
        height: 44.h,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selected.labelKey.tr(),
              style: theme.textStyle.copyWith(fontSize: 22.sp, height: 28 / 22, fontWeight: FontWeight.w700),
            ),
            6.w.width,
            if (total == null)
              ShimmerBox(width: 38.w, height: 22.h, radius: 11)
            else
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(color: theme.primaryTint, borderRadius: 11.circular),
                child: Text(
                  '$total',
                  style: theme.textStyle.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: theme.primaryDark,
                  ),
                ),
              ),
            6.w.width,
            AppIcon(AppIcons.down, size: 20.sp, color: theme.textSecondary),
          ],
        ),
      ),
    );
  }
}
