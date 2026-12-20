import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

/// Who the task is for: avatar, "Mijoz" over the name and, when a number is known, a call button.
class ClientCard extends StatelessWidget {
  /// Task whose client is shown.
  final TaskModel task;

  /// Builds the card.
  const ClientCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 12.w, 12.h),
      decoration: theme.panelDecor.copyWith(borderRadius: 18.circular),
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
                Text(TrWords.admClient.tr(), style: theme.cardSubtitle.copyWith(fontSize: 12.sp)),
                Text(
                  task.client,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          if (task.clientPhone.isNotEmpty)
            Semantics(
              button: true,
              label: TrWords.coCall.tr(),
              child: Material(
                color: theme.primaryTint,
                borderRadius: 12.circular,
                child: InkWell(
                  borderRadius: 12.circular,
                  onTap: () => launchUrl(Uri.parse('tel:${PhoneFormatter.apiValue(task.clientPhone)}')),
                  child: SizedBox(
                    width: 40.w,
                    height: 40.w,
                    child: Center(
                      child: AppIcon(AppIcons.phone, size: 20.sp, color: theme.primary),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
