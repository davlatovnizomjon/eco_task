import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/task_assignee.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';

import '../dialogs/responsible_sheet.dart';

/// Card of the people responsible for an order. One person is shown in full (name, phone and the call button); several
/// are shown as a row of overlapping avatars with a "+N" counter and open [ResponsibleSheet] on a tap.
class ResponsibleCard extends StatelessWidget {
  /// People responsible for the order; at least one.
  final List<TaskAssignee> people;

  /// Builds the card.
  const ResponsibleCard({super.key, required this.people});

  /// Avatars drawn before the "+N" counter.
  static const _shown = 3;

  @override
  Widget build(BuildContext context) {
    if (people.length == 1) {
      return CardWidget(
        padding: EdgeInsets.fromLTRB(16.w, 14.h, 12.w, 6.h),
        decoration: theme.panelDecor.copyWith(borderRadius: 18.circular),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                TrWords.coRespOne.tr(),
                style: theme.textStyle.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w600),
              ),
              ResponsibleRow(person: people.first),
            ],
          ),
        ),
      );
    }
    final extra = people.length - _shown;
    // The surface and the ink are separate layers, so the press effect is painted over the card, not under it.
    return DecoratedBox(
      decoration: theme.panelDecor.copyWith(borderRadius: 18.circular),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => ResponsibleSheet.show(context, people),
          borderRadius: 18.circular,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 14.w, 14.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    TrWords.coRespMany.tr(),
                    style: theme.textStyle.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w600),
                  ),
                ),
                for (final (i, a) in people.take(_shown).indexed)
                  Align(
                    widthFactor: i == 0 ? 1 : 0.7,
                    child: Container(
                      padding: 2.w.all,
                      decoration: BoxDecoration(color: theme.cardColor, shape: BoxShape.circle),
                      child: UserAvatar(a.user, size: 32.w),
                    ),
                  ),
                if (extra > 0)
                  Align(
                    widthFactor: 0.7,
                    child: Container(
                      width: 36.w,
                      height: 36.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.cardColorLight,
                        shape: BoxShape.circle,
                        border: Border.all(color: theme.cardColor, width: 2),
                      ),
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
                8.w.width,
                AppIcon(AppIcons.right, size: 18.sp, color: theme.grayText.withValues(alpha: 0.6)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
