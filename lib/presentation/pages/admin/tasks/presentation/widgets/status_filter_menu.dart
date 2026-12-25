import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/task_status.dart';
import 'package:eco_task/presentation/public/dialogs/floating_sheet.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

import 'admin_task_card.dart';

/// The status groups of the admin task list, in menu order (board 1.3).
enum TaskGroup {
  /// Every task.
  all({}),

  /// Client orders waiting for confirmation ("Kutilmoqda").
  review({TaskStatus.rev}),

  /// Not started ("Ochiq").
  fresh({TaskStatus.fresh}),

  /// Being worked on ("Bajarilmoqda").
  prog({TaskStatus.prog}),

  /// Completed ("Bajarildi").
  done({TaskStatus.done}),

  /// Canceled or failed ("Bekor qilindi").
  canceled({TaskStatus.canc, TaskStatus.fail});

  const TaskGroup(this.statuses);

  /// Statuses the group keeps; empty keeps all.
  final Set<TaskStatus> statuses;

  /// The group a query with [statuses] shows.
  static TaskGroup of(Set<TaskStatus> statuses) => values.firstWhere(
    (g) => g.statuses.length == statuses.length && g.statuses.containsAll(statuses),
    orElse: () => TaskGroup.all,
  );

  /// Name of the group.
  String get label => this == all ? TrWords.admAll.tr() : AdminStatus.label(statuses.first);

  /// Color of the group's dot; null for "Hammasi", which has a hollow ring.
  Color? get color => this == all ? null : AdminStatus.color(statuses.first);
}

/// The filter button next to the search field (boards 1.1, 1.4): a 44 px rounded square with the filter glyph. While a
/// group other than "Hammasi" is chosen it turns green-tinted and carries a small dot. A tap opens the group dialog.
class StatusFilterButton extends StatelessWidget {
  /// Group shown now.
  final TaskGroup selected;

  /// Called with the picked group.
  final ValueChanged<TaskGroup> onSelected;

  /// Builds the button.
  const StatusFilterButton({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final active = selected != TaskGroup.all;
    return Semantics(
      button: true,
      label: '${TrWords.admFilterA11y.tr()}: ${selected.label}',
      child: GestureDetector(
        onTap: () async {
          final picked = await StatusFilterDialog.show(context, selected);
          if (picked != null) onSelected(picked);
        },
        child: Container(
          width: 44.w,
          height: 44.w,
          decoration: BoxDecoration(
            color: active ? theme.primaryTint : theme.cardColor,
            borderRadius: 12.circular,
            border: Border.all(color: active ? Color.lerp(theme.line, theme.primary, 0.45)! : theme.line),
          ),
          alignment: Alignment.center,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              AppIcon(AppIcons.filterLines, size: 20.sp, color: active ? theme.primary : theme.text),
              if (active)
                Positioned(
                  top: -6.h,
                  right: -6.w,
                  child: Container(
                    width: 12.w,
                    height: 12.w,
                    decoration: BoxDecoration(
                      color: theme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.primaryTint, width: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Holat bo‘yicha saralash" (board 1.3): a [FloatingSheet] with the title,
/// a close button and one radio row per [TaskGroup] — a colored dot (a hollow ring for "Hammasi") and the name, bold
/// with a green check when chosen. Picking a row closes the dialog and returns the group.
class StatusFilterDialog extends StatelessWidget {
  /// Group chosen now.
  final TaskGroup selected;

  /// Builds the dialog body.
  const StatusFilterDialog({super.key, required this.selected});

  /// Opens the dialog; completes with the picked group, or null when it is dismissed.
  static Future<TaskGroup?> show(BuildContext context, TaskGroup selected) =>
      FloatingSheet.show<TaskGroup>(context, StatusFilterDialog(selected: selected));

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 2.h, 8.w, 6.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    TrWords.admFilterA11y.tr(),
                    style: theme.textStyle.copyWith(
                      fontSize: 17.sp,
                      height: 22 / 17,
                      leadingDistribution: TextLeadingDistribution.even,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: TrWords.coSheetClose.tr(),
                  child: InkResponse(
                    onTap: () => Navigator.pop(context),
                    radius: 22,
                    child: SizedBox(
                      width: 40.w,
                      height: 40.w,
                      child: Center(
                        child: AppIcon(AppIcons.xThin, size: 22.sp, color: theme.textSecondary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final (i, group) in TaskGroup.values.indexed)
            InkWell(
              onTap: () => Navigator.pop(context, group),
              child: Container(
                constraints: BoxConstraints(minHeight: 50.h),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                decoration: BoxDecoration(
                  border: i == 0 ? null : Border(top: BorderSide(color: theme.line, width: 0.5)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: group.color,
                        border: group.color == null ? Border.all(color: theme.grayText, width: 1.5) : null,
                      ),
                    ),
                    12.w.width,
                    Expanded(
                      child: Text(
                        group.label,
                        style: theme.textStyle.copyWith(
                          fontSize: 15.sp,
                          fontWeight: group == selected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (group == selected) AppIcon(AppIcons.checkMark, size: 20.sp, color: theme.primary),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
