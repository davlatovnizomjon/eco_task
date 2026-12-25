import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/dialogs/floating_sheet.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/input_box.dart';

import '../../bloc/bloc.dart';
import '../../../../widgets/sheet_header.dart';

/// "Vazifani bekor qilish" sheet: the title with a close button, the task code, a required reason field ("Sabab
/// mijoz va jamoaga yuboriladi.") and the red cancel button, disabled until a reason is typed. The button spins while the
/// request runs; the sheet closes itself when the bloc reports the cancel went through.
class CancelSheet extends StatefulWidget {
  /// Code of the task being canceled, shown under the title.
  final String code;

  /// True when a running task is closed as not done instead of canceled.
  final bool failed;

  /// Builds the sheet.
  const CancelSheet({super.key, required this.code, this.failed = false});

  /// Opens the sheet over [context]'s [TaskDetailBloc].
  static Future<void> show(BuildContext context, String code, {bool failed = false}) {
    final bloc = context.read<TaskDetailBloc>();
    return FloatingSheet.show<void>(
      context,
      BlocProvider.value(
        value: bloc,
        child: CancelSheet(code: code, failed: failed),
      ),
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
    final title = (widget.failed ? TrWords.admNotDone : TrWords.admCancelTask).tr();
    return BlocConsumer<TaskDetailBloc, TaskDetailState>(
      listenWhen: (prev, cur) => cur.finished,
      listener: (context, state) => Navigator.pop(context),
      builder: (context, state) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(title: title, subtitle: widget.code, onClose: state.busy ? null : () => Navigator.pop(context)),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InputBox(
                    controller: _reason,
                    title: TrWords.coCancelLabel.tr(),
                    compact: true,
                    lines: 4,
                    minHeight: 120.h,
                    // Only the button depends on the text, to switch between disabled and enabled.
                    onChanged: (_) => setState(() {}),
                  ),
                  6.h.height,
                  Text(
                    TrWords.admCancelHint.tr(),
                    style: theme.cardSubtitle.copyWith(fontSize: 12.sp, height: 17 / 12),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 34.h),
              child: PrimaryButton(
                text: title,
                height: 48.h,
                decoration: BoxDecoration(color: theme.red, borderRadius: 14.circular),
                textStyle: theme.textStyle.copyWith(fontWeight: FontWeight.w600, color: const Color(0xFFFFFFFF)),
                isLoading: state.busy,
                // Disabled (gray) until a reason is typed.
                onPressed: state.busy || _reason.text.trim().isEmpty
                    ? null
                    : () => context.read<TaskDetailBloc>().add(
                        widget.failed ? TaskDetailFailed(_reason.text) : TaskDetailCanceled(_reason.text),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
