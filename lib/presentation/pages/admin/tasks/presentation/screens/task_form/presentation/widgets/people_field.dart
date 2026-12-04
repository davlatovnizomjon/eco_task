import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';

import '../../bloc/bloc.dart';
import '../dialogs/people_sheet/people_sheet.dart';

/// The "Mijoz" or "Xodimlar" row of the task form: shows the choice and opens the picker.
class PeopleField extends StatelessWidget {
  /// True for the client field, false for the employees field.
  final bool clients;

  /// Builds the field.
  const PeopleField({super.key, required this.clients});

  /// Opens the picker and stores the result.
  static Future<void> pick(BuildContext context, {required bool clients}) async {
    final bloc = context.read<TaskFormBloc>();
    final state = bloc.state;
    final picked = await PeopleSheet.show(
      context,
      clients: clients,
      initial: clients
          ? [if (state.clientId.isNotEmpty) UserRef(id: state.clientId, name: state.clientName)]
          : state.staff,
    );
    if (picked == null || bloc.isClosed) return;
    if (!clients) {
      bloc.add(TaskFormStaffChanged(picked));
    } else if (picked.isNotEmpty) {
      bloc.add(TaskFormClientChanged(picked.first.id, picked.first.name));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskFormBloc, TaskFormState>(
      buildWhen: (a, b) => a.clientName != b.clientName || a.staff != b.staff || a.sending != b.sending,
      builder: (context, state) {
        final text = clients ? state.clientName : state.staff.map((u) => u.name.split(' ').first).join(', ');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text((clients ? TrWords.admClient : TrWords.admStaffLabel).tr(), style: theme.fieldLabel),
            6.h.height,
            GestureDetector(
              onTap: state.sending ? null : () => pick(context, clients: clients),
              child: Container(
                constraints: BoxConstraints(minHeight: 48.h),
                padding: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 6.h),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: 12.circular,
                  border: Border.all(color: theme.line),
                ),
                child: Row(
                  children: [
                    if (!clients && state.staff.isNotEmpty)
                      for (final u in state.staff.take(2))
                        Padding(
                          padding: EdgeInsets.only(right: 4.w),
                          child: UserAvatar(u, size: 30.w),
                        )
                    else
                      AppIcon(AppIcons.user, size: 20.sp, color: theme.grayText),
                    10.w.width,
                    Expanded(
                      child: Text(
                        text.isEmpty ? (clients ? TrWords.admClientHint : TrWords.admStaffHint).tr() : text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textStyle.copyWith(
                          fontWeight: FontWeight.w400,
                          color: text.isEmpty ? theme.grayText : theme.text,
                        ),
                      ),
                    ),
                    AppIcon(AppIcons.right, size: 18.sp, color: theme.grayText),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
