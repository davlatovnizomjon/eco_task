import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/infrastructure/dto/models/report_overview.dart';
import 'package:eco_task/presentation/public/widgets/shimmer_box.dart';
import 'package:eco_task/utils/formatters/money_formatter.dart';

/// First card of the report tab (boards 4.1, 4.2): a tinted gradient card with "Umumiy daromad", the big amount, the
/// currency chip (a tap switches dollars and so‘m) and two small cards: profit (green, up arrow) and expenses (orange,
/// down arrow). A null [overview] draws the amounts as shimmers.
class IncomeCard extends StatelessWidget {
  /// Numbers shown; null while loading.
  final ReportOverview? overview;

  /// Currency the card is asking for (`USD` or `UZS`), known even before the numbers arrive.
  final String currency;

  /// Switches the currency.
  final VoidCallback onToggle;

  /// Builds the card.
  const IncomeCard({super.key, required this.overview, required this.currency, required this.onToggle});

  /// [value] written in the card's currency: `48 600 $`, or `612,4 mln` for big so‘m amounts.
  static String amount(double value, String currency) {
    if (currency == 'USD') return MoneyFormatter.display(value);
    if (value.abs() < 1000000) return '${MoneyFormatter.number(value)} ${TrWords.coFSum.tr()}';
    final millions = (value / 1000000).toStringAsFixed(1).replaceAll('.', ',').replaceFirst(RegExp(r',0$'), '');
    return '$millions ${TrWords.rptMln.tr()}';
  }

  @override
  Widget build(BuildContext context) {
    final usd = currency == 'USD';
    Widget figure(double? value, TextStyle style, double shimmerWidth, double shimmerHeight) => value == null
        ? ShimmerBox(width: shimmerWidth, height: shimmerHeight, radius: 6)
        : Text(amount(value, currency), maxLines: 1, style: style);
    final mini = theme.textStyle.copyWith(
      fontSize: 15.sp,
      height: 19 / 15,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: 22.circular,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(theme.primary.withValues(alpha: 0.14), theme.cardColor),
            Color.alphaBlend(theme.primary.withValues(alpha: 0.05), theme.cardColor),
          ],
        ),
        border: Border.all(color: Color.alphaBlend(theme.primary.withValues(alpha: 0.16), theme.line)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(TrWords.rptIncome.tr(), style: theme.cardSubtitle.copyWith(fontSize: 13.sp)),
                    2.h.height,
                    SizedBox(
                      height: 36.h,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: figure(
                          overview?.income,
                          theme.textStyle.copyWith(
                            fontSize: 30.sp,
                            height: 36 / 30,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          150,
                          32,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: TrWords.rptCurrencyA11Y.tr(args: [currency]),
                child: Material(
                  color: theme.cardColor,
                  borderRadius: 14.circular,
                  elevation: 1.5,
                  shadowColor: const Color(0x260F2819),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onToggle,
                    child: Container(
                      constraints: BoxConstraints(minWidth: 44.w),
                      height: 44.w,
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      decoration: BoxDecoration(
                        borderRadius: 14.circular,
                        border: Border.all(
                          color: Color.alphaBlend(theme.primary.withValues(alpha: 0.35), theme.line),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            usd ? r'$' : TrWords.coFSum.tr(),
                            style: theme.textStyle.copyWith(
                              fontSize: usd ? 22.sp : 14.sp,
                              height: usd ? 24 / 22 : 16 / 14,
                              fontWeight: FontWeight.w800,
                              color: theme.primary,
                            ),
                          ),
                          Text(
                            currency,
                            style: theme.textStyle.copyWith(
                              fontSize: 9.sp,
                              height: 11 / 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.54,
                              color: theme.grayText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          12.h.height,
          Row(
            children: [
              Expanded(
                child: _Mini(
                  icon: AppIcons.trendUp,
                  color: theme.primary,
                  label: TrWords.rptProfit.tr(),
                  value: figure(overview?.profit, mini.copyWith(color: theme.primary), 80, 18),
                ),
              ),
              8.w.width,
              Expanded(
                child: _Mini(
                  icon: AppIcons.trendDown,
                  color: theme.warn,
                  label: TrWords.rptExpense.tr(),
                  value: figure(overview?.expense, mini.copyWith(color: theme.warn), 80, 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One of the two small cards under the amount: a tinted arrow tile, a caption and the figure.
class _Mini extends StatelessWidget {
  /// Arrow glyph.
  final String icon;

  /// Color of the tile and the figure.
  final Color color;

  /// Caption ("Foyda", "Harajat").
  final String label;

  /// The figure or its shimmer.
  final Widget value;

  /// Builds the card.
  const _Mini({required this.icon, required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: 14.circular,
        boxShadow: const [BoxShadow(color: Color(0x0F0F2819), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Row(
        children: [
          Container(
            width: 28.w,
            height: 28.w,
            decoration: BoxDecoration(
              color: Color.alphaBlend(color.withValues(alpha: 0.14), theme.cardColor),
              borderRadius: 9.circular,
            ),
            child: Center(
              child: AppIcon(icon, size: 16.sp, color: color),
            ),
          ),
          8.w.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.cardSubtitle.copyWith(fontSize: 11.sp)),
                FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
