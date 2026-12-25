import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

import 'detail_card.dart';

/// Who the task is for: the avatar, the name and a round call button when the phone is known.
class ClientCard extends StatelessWidget {
  /// Task whose client is shown.
  final TaskModel task;

  /// Builds the card.
  const ClientCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return DetailCard(
      padding: EdgeInsets.fromLTRB(14.w, 10.h, 10.w, 10.h),
      child: Row(
        children: [
          UserAvatar(
            UserRef(id: task.clientId, name: task.client),
            size: 40.w,
          ),
          12.w.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TrWords.admClient.tr(),
                  style: theme.cardSubtitle.copyWith(fontSize: 12.sp, height: 15 / 12),
                ),
                1.h.height,
                Text(
                  task.client,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(
                    height: 20 / 15,
                    leadingDistribution: TextLeadingDistribution.even,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (task.clientPhone.isNotEmpty) ...[
            12.w.width,
            Semantics(
              button: true,
              label: TrWords.coCall.tr(),
              child: Material(
                type: MaterialType.transparency,
                shape: CircleBorder(side: BorderSide(color: theme.line)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => launchUrl(Uri.parse('tel:${PhoneFormatter.apiValue(task.clientPhone)}')),
                  child: SizedBox.square(
                    dimension: 40.w,
                    child: Center(
                      child: AppIcon(AppIcons.call, size: 20.sp, color: theme.primary),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
