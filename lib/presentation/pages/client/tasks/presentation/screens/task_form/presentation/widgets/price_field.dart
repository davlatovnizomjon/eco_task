import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/utils/formatters/money_formatter.dart';

import '../../bloc/bloc.dart';

/// "Narxi" field: the price typed with thousands grouping and the so‘m / $ switch at its right end.
class PriceField extends StatelessWidget {
  /// Controller of the price text; owned by the form so editing can pre-fill it.
  final TextEditingController controller;

  /// Builds the field.
  const PriceField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TaskFormBloc>();
    return BlocBuilder<TaskFormBloc, TaskFormState>(
      buildWhen: (a, b) => a.currency != b.currency || a.sending != b.sending,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(TrWords.coFPrice.tr(), style: theme.fieldLabel),
            6.h.height,
            Container(
              padding: EdgeInsets.fromLTRB(14.w, 0, 5.w, 0),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: 12.circular,
                border: Border.all(color: theme.line),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      enabled: !state.sending,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [MoneyInputFormatter()],
                      onChanged: (v) => bloc.add(TaskFormRewardChanged(v)),
                      cursorColor: theme.primary,
                      style: theme.textStyle,
                      decoration: InputDecoration(
                        hintText: TrWords.coFPriceHint.tr(),
                        hintStyle: theme.textStyle.copyWith(fontWeight: FontWeight.w400, color: theme.grayText),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 15.h),
                      ),
                    ),
                  ),
                  Semantics(
                    label: TrWords.coFCurrency.tr(),
                    child: Container(
                      padding: 3.w.all,
                      decoration: BoxDecoration(color: theme.cardColorLight, borderRadius: 10.circular),
                      child: Stack(
                        children: [
                          // The green thumb glides under the chosen side.
                          AnimatedPositionedDirectional(
                            duration: _Unit.slide,
                            curve: Curves.easeOutCubic,
                            start: state.currency == 'uzs' ? 0 : _Unit.width.w + 2.w,
                            top: 0,
                            width: _Unit.width.w,
                            height: 30.h,
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: theme.primary, borderRadius: 8.circular),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 2.w,
                            children: [
                              _Unit(
                                label: TrWords.coFSum.tr(),
                                selected: state.currency == 'uzs',
                                onTap: () => bloc.add(const TaskFormCurrencyChanged('uzs')),
                              ),
                              _Unit(
                                label: r'$',
                                selected: state.currency == 'usd',
                                onTap: () => bloc.add(const TaskFormCurrencyChanged('usd')),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// One side of the currency switch: its label, which turns white as the thumb arrives under it.
class _Unit extends StatelessWidget {
  /// Width of a side (and of the thumb) in design pixels.
  static const width = 50;

  /// How long the thumb and the label colors take to change.
  static const slide = Duration(milliseconds: 260);

  /// Text of the side.
  final String label;

  /// True for the active currency.
  final bool selected;

  /// Picks this currency.
  final VoidCallback onTap;

  /// Builds the side.
  const _Unit({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: width.w,
        height: 30.h,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: slide,
            style: theme.textStyle.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: selected ? theme.onPrimary : theme.textSecondary,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
