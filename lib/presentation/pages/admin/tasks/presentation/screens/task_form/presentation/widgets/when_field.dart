import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

import '../../bloc/bloc.dart';
import '../dialogs/due_date_dialog.dart';
import 'picker_field.dart';

/// "Sana va vaqt" field: a tappable row showing the picked moment (or the grey invitation to pick one) that opens
/// [DueDateDialog]; a red border and note appear after a send attempt without a date.
class WhenField extends StatelessWidget {
  /// Builds the field.
  const WhenField({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TaskFormBloc>();
    return BlocBuilder<TaskFormBloc, TaskFormState>(
      buildWhen: (a, b) => a.due != b.due || a.showErrors != b.showErrors || a.sending != b.sending,
      builder: (context, state) {
        final due = state.due;
        final error = state.visibleDueError;
        return PickerField(
          label: TrWords.coFWhen.tr(),
          leading: AppIcon(AppIcons.cal, size: 20.sp, color: theme.grayText),
          text: due == null ? '' : DateFormatter.full(due),
          hint: TrWords.coFWhenHint.tr(),
          error: error,
          onTap: state.sending
              ? null
              : () async {
                  final picked = await showBottomDialog<DateTime>(DueDateDialog(initial: due), context);
                  if (picked != null) bloc.add(TaskFormDueChanged(picked));
                },
        );
      },
    );
  }
}
