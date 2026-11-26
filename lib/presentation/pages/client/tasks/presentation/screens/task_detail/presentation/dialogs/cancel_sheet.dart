import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/input_box.dart';

import '../../bloc/bloc.dart';

/// "Buyurtmani bekor qilish" sheet: the order code, a required reason field ("Sabab dispetcherga yuboriladi.") and the
/// red cancel button. The button spins and the field locks while the request runs; the sheet closes itself when the
/// bloc reports the cancel went through.
class CancelSheet extends StatefulWidget {
  /// Code of the order being canceled, shown under the title.
  final String code;

  /// Builds the sheet.
  const CancelSheet({super.key, required this.code});

  /// Opens the sheet over [context]'s [TaskDetailBloc].
  static Future<void> show(BuildContext context, String code) {
    final bloc = context.read<TaskDetailBloc>();
    return showBottomDialog<void>(
      BlocProvider.value(value: bloc, child: CancelSheet(code: code)),
      context,
    );
  }

  @override
  State<CancelSheet> createState() => _CancelSheetState();
}

/// Owns the reason controller and the "must not be blank" hint.
class _CancelSheetState extends State<CancelSheet> {
  /// Text of the reason field.
  final _reason = TextEditingController();

  /// True after a send attempt with a blank reason.
  bool _missing = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  /// Sends the reason, or flags the blank field.
  void _send(BuildContext context) {
    if (_reason.text.trim().isEmpty) {
      setState(() => _missing = true);
      return;
    }
    context.read<TaskDetailBloc>().add(TaskDetailCanceled(_reason.text));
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
          Text(
            TrWords.coCancelT.tr(),
            style: theme.textStyle.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700),
          ),
          2.h.height,
          Text(widget.code, style: theme.cardSubtitle),
          14.h.height,
          InputBox(
            controller: _reason,
            title: TrWords.coCancelLabel.tr(),
            hint: '',
            lines: 4,
            errorText: _missing ? TrWords.coCancelNeed.tr() : null,
            onChanged: (_) {
              if (_missing) setState(() => _missing = false);
            },
          ),
          6.h.height,
          Text(TrWords.coCancelHint.tr(), style: theme.cardSubtitle),
          16.h.height,
          PrimaryButton.danger(
            text: TrWords.coCancelOrder.tr(),
            height: 52.h,
            isLoading: state.busy,
            onPressed: state.busy ? null : () => _send(context),
          ),
          8.h.height,
        ],
      ),
    );
  }
}
