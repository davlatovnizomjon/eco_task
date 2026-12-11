import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/task_status.dart';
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
              AppIcon(AppIcons.filter, size: 20.sp, color: active ? theme.primary : theme.text),
              if (active)
                Positioned(
                  top: -7.h,
                  right: -7.w,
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

/// "Holat bo‘yicha saralash" (board 1.3): a card floating 12 px above the bottom edge over a light scrim, with the title,
/// a close button and one radio row per [TaskGroup] — a colored dot (a hollow ring for "Hammasi") and the name, bold
/// when chosen. Picking a row closes the dialog and returns the group.
class StatusFilterDialog extends StatelessWidget {
  /// Group chosen now.
  final TaskGroup selected;

  /// Builds the dialog body.
  const StatusFilterDialog({super.key, required this.selected});

  /// Opens the dialog; completes with the picked group, or null when it is dismissed.
  static Future<TaskGroup?> show(BuildContext context, TaskGroup selected) => showModalBottomSheet<TaskGroup>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0xFF08120C).withValues(alpha: 0.3),
    elevation: 0,
    builder: (_) => StatusFilterDialog(selected: selected),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h + MediaQuery.of(context).padding.bottom * 0.4),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: 16.circular,
          boxShadow: const [BoxShadow(offset: Offset(0, 12), blurRadius: 32, color: Color(0x2E08120C))],
        ),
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
                      style: theme.textStyle.copyWith(fontSize: 17.sp, height: 22 / 17, fontWeight: FontWeight.w700),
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
                          child: AppIcon(AppIcons.x, size: 20.sp, color: theme.textSecondary),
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
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
