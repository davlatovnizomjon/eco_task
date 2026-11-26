import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

import '../../bloc/bloc.dart';
import '../dialogs/due_date_dialog.dart';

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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(TrWords.coFWhen.tr(), style: theme.fieldLabel),
            6.h.height,
            GestureDetector(
              onTap: state.sending
                  ? null
                  : () async {
                      final picked = await showBottomDialog<DateTime>(DueDateDialog(initial: due), context);
                      if (picked != null) bloc.add(TaskFormDueChanged(picked));
                    },
              child: Container(
                constraints: BoxConstraints(minHeight: 56.h),
                padding: EdgeInsets.fromLTRB(14.w, 8.h, 12.w, 8.h),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: 12.circular,
                  border: Border.all(color: error == null ? theme.line : theme.red, width: error == null ? 1 : 1.5),
                ),
                child: Row(
                  children: [
                    AppIcon(AppIcons.cal, size: 20.sp, color: theme.grayText),
                    12.w.width,
                    Expanded(
                      child: Text(
                        due == null ? TrWords.coFWhenHint.tr() : DateFormatter.dayTime(due),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textStyle.copyWith(
                          fontWeight: FontWeight.w400,
                          color: due == null ? theme.grayText : theme.text,
                        ),
                      ),
                    ),
                    AppIcon(AppIcons.right, size: 18.sp, color: theme.grayText),
                  ],
                ),
              ),
            ),
            if (error != null) ...[
              4.h.height,
              Text(error, style: theme.cardSubtitle.copyWith(color: theme.red)),
            ],
          ],
        );
      },
    );
  }
}
