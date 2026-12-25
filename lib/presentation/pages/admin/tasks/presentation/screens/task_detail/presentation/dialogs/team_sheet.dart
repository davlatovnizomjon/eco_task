import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/task_assignee.dart';
import 'package:eco_task/presentation/public/dialogs/floating_sheet.dart';
import 'package:eco_task/presentation/public/toast/toast.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

import '../../../../widgets/sheet_header.dart';

/// "Jamoa" sheet: every person responsible for the task with their phone number and a call button.
class TeamSheet extends StatelessWidget {
  /// People to list.
  final List<TaskAssignee> people;

  /// Builds the sheet.
  const TeamSheet({super.key, required this.people});

  /// Opens the sheet for [people].
  static Future<void> show(BuildContext context, List<TaskAssignee> people) =>
      FloatingSheet.show<void>(context, TeamSheet(people: people));

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return SizedBox(
      // The board's sheet starts 120 under the status bar, however many people there are.
      height: media.size.height - media.padding.top - 120.h - FloatingSheet.bottomGap(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(title: TrWords.admTeamCard.tr(), onClose: () => Navigator.pop(context)),
          Container(height: 0.5, color: theme.line),
          Expanded(
            child: ListView(
              primary: false,
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.only(bottom: 16.h),
              children: [
                for (final (i, a) in people.indexed) ...[
                  if (i > 0) Container(height: 0.5, color: theme.line),
                  ResponsibleRow(person: a),
                ],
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
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 12.w, 10.h),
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
                  style: theme.textStyle.copyWith(
                    fontSize: 14.sp,
                    height: 18 / 14,
                    leadingDistribution: TextLeadingDistribution.even,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (user.phone.isNotEmpty) ...[
                  1.h.height,
                  GestureDetector(
                    onTap: () => _call(context, user.phone),
                    child: Text(
                      PhoneFormatter.display(user.phone),
                      style: theme.textStyle.copyWith(
                        fontSize: 13.sp,
                        height: 17 / 13,
                        fontWeight: FontWeight.w400,
                        color: theme.primary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (user.phone.isNotEmpty)
            Semantics(
              button: true,
              label: TrWords.coCall.tr(),
              child: Material(
                color: theme.primaryTint,
                shape: const CircleBorder(),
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
                      child: AppIcon(AppIcons.phone, size: 18.sp, color: theme.primary),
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
