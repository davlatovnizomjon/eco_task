import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/input_box.dart';

import '../../bloc/bloc.dart';

/// "Vazifani bekor qilish" sheet: the title with a close button, the task code, a required reason field ("Sabab
/// mijoz va jamoaga yuboriladi.") and the red cancel button, disabled until a reason is typed. The button spins while the
/// request runs; the sheet closes itself when the bloc reports the cancel went through.
class CancelSheet extends StatefulWidget {
  /// Code of the task being canceled, shown under the title.
  final String code;

  /// Builds the sheet.
  const CancelSheet({super.key, required this.code});

  /// Opens the sheet over [context]'s [TaskDetailBloc].
  static Future<void> show(BuildContext context, String code) {
    final bloc = context.read<TaskDetailBloc>();
    return showBottomDialog<void>(
      BlocProvider.value(
        value: bloc,
        child: CancelSheet(code: code),
      ),
      context,
    );
  }

  @override
  State<CancelSheet> createState() => _CancelSheetState();
}

/// Owns the reason controller.
class _CancelSheetState extends State<CancelSheet> {
  /// Text of the reason field.
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskDetailBloc, TaskDetailState>(
      listenWhen: (prev, cur) => cur.finished,
      listener: (context, state) => Navigator.pop(context),
      builder: (context, state) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      TrWords.admCancelTask.tr(),
                      style: theme.textStyle.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700),
                    ),
                    2.h.height,
                    Text(widget.code, style: theme.cardSubtitle),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: TrWords.coSheetClose.tr(),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: state.busy ? null : () => Navigator.pop(context),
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
          14.h.height,
          InputBox(
            controller: _reason,
            title: TrWords.coCancelLabel.tr(),
            hint: '',
            lines: 4,
            // Only the button depends on the text, to switch between disabled and enabled.
            onChanged: (_) => setState(() {}),
          ),
          6.h.height,
          Text(TrWords.admCancelHint.tr(), style: theme.cardSubtitle),
          16.h.height,
          PrimaryButton(
            text: TrWords.admCancelTask.tr(),
            height: 52.h,
            decoration: BoxDecoration(color: theme.red, borderRadius: 12.circular),
            textStyle: theme.textStyle.copyWith(fontWeight: FontWeight.w600, color: const Color(0xFFFFFFFF)),
            isLoading: state.busy,
            // Disabled (gray) until a reason is typed.
            onPressed: state.busy || _reason.text.trim().isEmpty
                ? null
                : () => context.read<TaskDetailBloc>().add(TaskDetailCanceled(_reason.text)),
          ),
          8.h.height,
        ],
      ),
    );
  }
}
