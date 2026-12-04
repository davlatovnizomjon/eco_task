import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/infrastructure/dto/models/task_assignee.dart';
import 'package:eco_task/presentation/public/toast/toast.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

/// "Jamoa" sheet: every person responsible for the task with their phone number and a call button.
class TeamSheet extends StatelessWidget {
  /// People to list.
  final List<TaskAssignee> people;

  /// Builds the sheet.
  const TeamSheet({super.key, required this.people});

  /// Opens the sheet for [people].
  static Future<void> show(BuildContext context, List<TaskAssignee> people) =>
      showBottomDialog<void>(TeamSheet(people: people), context);

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  TrWords.admTeamCard.tr(),
                  style: theme.textStyle.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700),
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
          Flexible(
            // Moves only when the people do not fit; a short list stays put, without bounce.
            child: ListView(
              shrinkWrap: true,
              primary: false,
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                for (final (i, a) in people.indexed)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: i == 0 ? null : Border(top: BorderSide(color: theme.line, width: 0.5)),
                    ),
                    child: ResponsibleRow(person: a),
                  ),
              ],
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

  /// Opens the phone app with [phone] already typed; a device that cannot call gets the number copied instead.
  Future<void> _call(BuildContext context, String phone) async {
    final number = PhoneFormatter.apiValue(phone);
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse('tel:$number'));
    } catch (_) {}
    if (opened) return;
    await Clipboard.setData(ClipboardData(text: number));
    if (context.mounted) showToast(context, '${TrWords.coCopied.tr()}: $number');
  }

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
                if (user.phone.isNotEmpty)
                  GestureDetector(
                    onTap: () => _call(context, user.phone),
                    child: Text(
                      PhoneFormatter.display(user.phone),
                      style: theme.textStyle.copyWith(fontSize: 14.sp, color: theme.primary),
                    ),
                  ),
              ],
            ),
          ),
          if (user.phone.isNotEmpty)
            Semantics(
              button: true,
              label: TrWords.coCall.tr(),
              child: Material(
                color: theme.primaryTint,
                borderRadius: 12.circular,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _call(context, user.phone),
                  // Stronger than the default: the button itself is already tinted.
                  splashColor: theme.primary.withValues(alpha: 0.28),
                  highlightColor: theme.primary.withValues(alpha: 0.16),
                  hoverColor: theme.primary.withValues(alpha: 0.12),
                  child: SizedBox.square(
                    dimension: 40.w,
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
