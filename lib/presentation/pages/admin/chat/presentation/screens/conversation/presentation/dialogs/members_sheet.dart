import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';

/// "A’zolar": everyone in the room, those online first with a green dot, each with their role.
class MembersSheet extends StatelessWidget {
  /// Members of the room.
  final List<UserRef> members;

  /// Ids of those connected right now.
  final Set<String> online;

  /// Id of the signed-in account.
  final String meId;

  /// Builds the sheet; use [show].
  const MembersSheet({super.key, required this.members, required this.online, required this.meId});

  /// Opens the sheet.
  static Future<void> show(
    BuildContext context, {
    required List<UserRef> members,
    required Set<String> online,
    required String meId,
  }) => showBottomDialog<void>(MembersSheet(members: members, online: online, meId: meId), context);

  @override
  Widget build(BuildContext context) {
    final rows = [...members]..sort((a, b) => (online.contains(b.id) ? 1 : 0) - (online.contains(a.id) ? 1 : 0));
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      TrWords.admMembers.tr(),
                      style: theme.textStyle.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700),
                    ),
                    Text.rich(
                      TextSpan(
                        text: '${TrWords.admMembersN.tr(args: ['${members.length}'])} · ',
                        children: [
                          TextSpan(
                            text: TrWords.admOnlineN.tr(args: ['${online.length}']),
                            style: TextStyle(color: theme.primary, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      style: theme.cardSubtitle.copyWith(fontSize: 13.sp),
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: TrWords.coSheetClose.tr(),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    customBorder: const CircleBorder(),
                    child: SizedBox.square(
                      dimension: 40.w,
                      child: Center(
                        child: AppIcon(AppIcons.x, size: 22.sp, color: theme.textSecondary),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          10.h.height,
          Expanded(
            child: ListView.separated(
              itemCount: rows.length,
              separatorBuilder: (_, _) => Divider(height: 1, indent: 52.w, color: theme.line),
              itemBuilder: (context, i) {
                final user = rows[i];
                final here = online.contains(user.id);
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          UserAvatar(user, size: 40.w),
                          if (here)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 11.w,
                                height: 11.w,
                                decoration: BoxDecoration(
                                  color: theme.online,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: theme.cardColor, width: 2),
                                ),
                              ),
                            ),
                        ],
                      ),
                      12.w.width,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.id == meId ? TrWords.admYou.tr(args: [user.name]) : user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textStyle.copyWith(fontWeight: FontWeight.w600),
                            ),
                            if (here)
                              Text(
                                TrWords.admOnline.tr(),
                                style: theme.cardSubtitle.copyWith(fontSize: 13.sp, color: theme.primary),
                              ),
                          ],
                        ),
                      ),
                      Text(user.role?.title ?? '', style: theme.cardSubtitle.copyWith(fontSize: 12.sp)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
