import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/task_assignee.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';

import '../dialogs/team_sheet.dart';
import 'detail_card.dart';

/// The team of a task: how many people and up to three avatars with "+N"; opens the "Jamoa" sheet.
class TeamCard extends StatelessWidget {
  /// People assigned to the task.
  final List<TaskAssignee> people;

  /// Builds the card.
  const TeamCard({super.key, required this.people});

  /// Avatars drawn before "+N".
  static const _shown = 3;

  /// One 30 px circle with a 2 px ring in the card's color; the circles touch, so a ring covers the edge of the previous one.
  Widget _circle(Widget child) => Container(
    width: 30.w,
    height: 30.w,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: theme.cardColor, spreadRadius: 2)],
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final extra = people.length - _shown;
    return DetailCard(
      onTap: () => TeamSheet.show(context, people),
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 12.w, 12.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TrWords.admTeamCard.tr(),
                  style: theme.cardSubtitle.copyWith(fontSize: 12.sp, height: 15 / 12),
                ),
                1.h.height,
                Text(
                  TrWords.admTeamCount.tr(args: ['${people.length}']),
                  style: theme.textStyle.copyWith(
                    height: 20 / 15,
                    leadingDistribution: TextLeadingDistribution.even,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          for (final a in people.take(_shown)) _circle(UserAvatar(a.user, size: 30.w)),
          if (extra > 0)
            _circle(
              Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(color: theme.cardColorLight, shape: BoxShape.circle),
                child: Text(
                  '+$extra',
                  style: theme.textStyle.copyWith(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: theme.textSecondary,
                  ),
                ),
              ),
            ),
          12.w.width,
          AppIcon(AppIcons.rightThin, size: 18.sp, color: theme.grayText),
        ],
      ),
    );
  }
}
