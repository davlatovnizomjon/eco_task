import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';

import '../../bloc/bloc.dart';
import '../dialogs/people_sheet/people_sheet.dart';
import 'picker_field.dart';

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
        final text = clients ? state.clientName : state.staff.map((u) => _short(u.name)).join(', ');
        return PickerField(
          label: (clients ? TrWords.admClient : TrWords.admStaffLabel).tr(),
          avatars: !clients && state.staff.isNotEmpty,
          leading: !clients && state.staff.isNotEmpty
              ? Row(children: [for (final (i, u) in state.staff.take(2).indexed) _avatar(i, u)])
              : AppIcon(AppIcons.user, size: 20.sp, color: theme.grayText),
          text: text,
          hint: (clients ? TrWords.admClientHint : TrWords.admStaffHint).tr(),
          onTap: state.sending ? null : () => pick(context, clients: clients),
        );
      },
    );
  }

  /// `Sardor Karimov` → `Sardor K.`
  static String _short(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.length > 1 ? '${parts.first} ${parts[1][0]}.' : parts.first;
  }

  /// One 30 px avatar ringed with the field's color; the second covers 8 px of the first.
  Widget _avatar(int index, UserRef user) => Align(
    widthFactor: index == 0 ? 1 : 22 / 30,
    alignment: Alignment.centerRight,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: theme.cardColor, spreadRadius: 2)],
      ),
      child: UserAvatar(user, size: 30.w),
    ),
  );
}
