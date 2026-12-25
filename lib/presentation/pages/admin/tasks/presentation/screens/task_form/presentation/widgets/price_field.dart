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
            Text(
              TrWords.coFPrice.tr(),
              style: theme.fieldLabel.copyWith(fontSize: 12.sp, height: 15 / 12),
            ),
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
                      style: theme.textStyle.copyWith(fontSize: 14.sp, height: 20 / 14, fontWeight: FontWeight.w400),
                      decoration: InputDecoration(
                        hintText: TrWords.coFPriceHint.tr(),
                        hintStyle: theme.textStyle.copyWith(
                          fontSize: 14.sp,
                          height: 20 / 14,
                          fontWeight: FontWeight.w400,
                          color: theme.grayText,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 13.h),
                      ),
                    ),
                  ),
                  Semantics(
                    label: TrWords.coFCurrency.tr(),
                    child: Container(
                      padding: 3.w.all,
                      decoration: BoxDecoration(color: theme.cardColorLight, borderRadius: 10.circular),
                      child: Row(
                        children: [
                          _Unit(
                            label: TrWords.coFSum.tr(),
                            selected: state.currency == 'uzs',
                            onTap: () => bloc.add(const TaskFormCurrencyChanged('uzs')),
                          ),
                          2.w.width,
                          _Unit(
                            label: r'$',
                            selected: state.currency == 'usd',
                            onTap: () => bloc.add(const TaskFormCurrencyChanged('usd')),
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

/// One side of the currency switch.
class _Unit extends StatelessWidget {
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
      child: Container(
        height: 30.h,
        constraints: BoxConstraints(minWidth: 46.w),
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: selected ? theme.primary : null, borderRadius: 8.circular),
        child: Text(
          label,
          style: theme.textStyle.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: selected ? theme.onPrimary : theme.textSecondary,
          ),
        ),
      ),
    );
  }
}
