import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// One row of [TaskMenu].
typedef TaskMenuAction = ({String icon, String label, bool danger, VoidCallback onTap});

/// Menu of the task page's three dots (board 2.6): a 236 px card under the header with 42 px rows.
class TaskMenu extends StatelessWidget {
  /// Rows, from top to bottom.
  final List<TaskMenuAction> actions;

  /// Builds the menu.
  const TaskMenu({super.key, required this.actions});

  /// Opens the menu; a tap outside closes it.
  static Future<void> show(BuildContext context, List<TaskMenuAction> actions) => showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (_, _, _) => TaskMenu(actions: actions),
    transitionBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
  );

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topRight,
      child: Container(
        width: 236.w,
        margin: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 56.h, right: 12.w),
        decoration: BoxDecoration(
          borderRadius: 16.circular,
          boxShadow: const [BoxShadow(offset: Offset(0, 14), blurRadius: 36, color: Color(0x2E0F1914))],
        ),
        child: Material(
          color: theme.cardColor,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: 16.circular,
            side: BorderSide(color: theme.line),
          ),
          child: Padding(
            padding: 5.0.all,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 2.h,
              children: [
                for (final (i, action) in actions.indexed)
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      action.onTap();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
                      decoration: BoxDecoration(
                        border: i == 0 ? null : Border(top: BorderSide(color: theme.line)),
                      ),
                      child: Row(
                        children: [
                          AppIcon(action.icon, size: 20.sp, color: action.danger ? theme.red : theme.textSecondary),
                          10.w.width,
                          Expanded(
                            child: Text(
                              action.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textStyle.copyWith(
                                fontSize: 14.sp,
                                color: action.danger ? theme.red : theme.text,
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
        ),
      ),
    );
  }
}
