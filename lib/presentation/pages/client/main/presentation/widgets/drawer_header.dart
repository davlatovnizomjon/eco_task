import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/app_user.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

/// Top of the client's menu: a 64 px avatar, the name (18 px bold) and the phone number under it, closed by a hairline.
/// It starts below the status bar.
class ClientDrawerHeader extends StatelessWidget {
  /// Signed-in client shown in the header.
  final AppUser me;

  /// Builds the header.
  const ClientDrawerHeader({super.key, required this.me});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, MediaQuery.of(context).padding.top + 16.h, 20.w, 20.h),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            me.hasName ? me.ref : UserRef(id: me.id, name: '', avatarUrl: me.avatarUrl),
            size: 64.w,
          ),
          12.h.height,
          Text(
            me.hasName ? me.name : TrWords.coNoName.tr(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textStyle.copyWith(fontSize: 18.sp, height: 24 / 18, fontWeight: FontWeight.w700),
          ),
          if (me.phone.isNotEmpty) ...[2.h.height, Text(PhoneFormatter.display(me.phone), style: theme.cardSubtitle)],
        ],
      ),
    );
  }
}
