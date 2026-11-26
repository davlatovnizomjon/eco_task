import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/task_assignee.dart';
import 'package:eco_task/presentation/pages/client/tasks/tasks.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/user_avatar.dart';

/// Top bar of the order chat: back chevron, "Chat" over the order code and, at the right, the avatars of the people
/// responsible for the order (a tap opens their list with phone numbers). The people are known only when the order was
/// opened before; without them the chip is hidden.
class OrderChatBar extends StatelessWidget {
  /// Code of the order, e.g. `ECO-2041`; empty when unknown.
  final String code;

  /// People responsible for the order; empty hides the chip.
  final List<TaskAssignee> people;

  /// Builds the bar.
  const OrderChatBar({super.key, required this.code, required this.people});

  /// Avatars drawn before the "+N" counter.
  static const _shown = 3;

  @override
  Widget build(BuildContext context) {
    final extra = people.length - _shown;
    return InnerBar(
      center: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            TrWords.coChat.tr(),
            style: theme.textStyle.copyWith(fontSize: 16.sp, height: 20 / 16, fontWeight: FontWeight.w600),
          ),
          if (code.isNotEmpty) Text(code, style: theme.cardSubtitle.copyWith(fontSize: 12.sp)),
        ],
      ),
      actions: [
        if (people.isNotEmpty)
          Semantics(
            button: true,
            label: TrWords.coChatPeople.tr(),
            child: GestureDetector(
              onTap: () => ResponsibleSheet.show(context, people),
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  for (final (i, a) in people.take(_shown).indexed)
                    Align(
                      widthFactor: i == 0 ? 1 : 0.6,
                      child: Container(
                        padding: 1.5.w.all,
                        decoration: BoxDecoration(color: theme.cardColor, shape: BoxShape.circle),
                        child: UserAvatar(a.user, size: 26.w),
                      ),
                    ),
                  if (extra > 0)
                    Padding(
                      padding: EdgeInsets.only(left: 4.w),
                      child: Text(
                        '+$extra',
                        style: theme.textStyle.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: theme.textSecondary,
                        ),
                      ),
                    ),
                  AppIcon(AppIcons.right, size: 16.sp, color: theme.grayText),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
