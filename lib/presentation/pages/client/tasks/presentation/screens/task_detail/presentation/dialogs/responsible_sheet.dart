import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/infrastructure/dto/models/task_assignee.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/user_avatar.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

/// "Mas’ul shaxslar" sheet: every person responsible for the order with their phone number and a call button.
class ResponsibleSheet extends StatelessWidget {
  /// People to list.
  final List<TaskAssignee> people;

  /// Builds the sheet.
  const ResponsibleSheet({super.key, required this.people});

  /// Opens the sheet for [people].
  static Future<void> show(BuildContext context, List<TaskAssignee> people) =>
      showBottomDialog<void>(ResponsibleSheet(people: people), context);

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            TrWords.coRespMany.tr(),
            style: theme.textStyle.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700),
          ),
          10.h.height,
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [for (final a in people) ResponsibleRow(person: a)],
            ),
          ),
        ],
      ),
    );
  }
}

/// One responsible person: avatar, name, phone and the call button.
class ResponsibleRow extends StatelessWidget {
  /// The person and their assignment.
  final TaskAssignee person;

  /// Builds the row.
  const ResponsibleRow({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    final user = person.user;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          UserAvatar(user, size: 40.w),
          12.w.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w600),
                ),
                if (user.phone.isNotEmpty) Text(PhoneFormatter.display(user.phone), style: theme.cardSubtitle),
              ],
            ),
          ),
          if (user.phone.isNotEmpty)
            Semantics(
              button: true,
              label: TrWords.coCall.tr(),
              child: GestureDetector(
                onTap: () => launchUrl(Uri.parse('tel:${PhoneFormatter.apiValue(user.phone)}')),
                child: Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(color: theme.primaryTint, borderRadius: 12.circular),
                  alignment: Alignment.center,
                  child: AppIcon(AppIcons.phone, size: 20.sp, color: theme.primary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
