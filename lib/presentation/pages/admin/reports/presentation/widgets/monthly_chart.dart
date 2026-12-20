import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/report_overview.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// Third card of the report tab: "Oylik bajarilgan vazifalar" with a year switch and twelve bars. A bar is as tall as
/// its count against the busiest month; the current month is drawn in strong green and bold, months still to come show
/// "–". With no finished task at all the bars are small gray stubs under "Hali bajarilgan vazifalar yo‘q". A null
/// [overview] draws shimmering bars.
class MonthlyChart extends StatelessWidget {
  /// Numbers shown; null while loading.
  final ReportOverview? overview;

  /// Year of the bars (kept by the bloc, so the label is right even while loading).
  final int year;

  /// Moves the year by −1 or +1.
  final ValueChanged<int> onYear;

  /// Builds the card.
  const MonthlyChart({super.key, required this.overview, required this.year, required this.onYear});

  @override
  Widget build(BuildContext context) {
    final o = overview;
    final now = DateTime.now();
    final canPrev = o != null && year > o.firstYear;
    final canNext = o != null && year < o.currentYear;
    final values = o?.monthly ?? List.filled(12, 0);
    final top = values.fold(0, (a, b) => a > b ? a : b);
    final empty = o != null && o.monthlyEmpty;
    Widget step(String label, String icon, bool enabled, int delta) => Semantics(
      button: true,
      label: label,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Material(
          color: theme.cardColorLight,
          borderRadius: 10.circular,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? () => onYear(delta) : null,
            child: SizedBox.square(
              dimension: 30.w,
              child: Center(
                child: AppIcon(icon, size: 16.sp, color: enabled ? theme.text : theme.grayText),
              ),
            ),
          ),
        ),
      ),
    );
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: theme.panelDecor.copyWith(borderRadius: 20.circular),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  TrWords.rptMonthly.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w700),
                ),
              ),
              8.w.width,
              step(TrWords.rptPrevYear.tr(), AppIcons.left, canPrev, -1),
              SizedBox(
                width: 52.w,
                child: Text(
                  '$year',
                  textAlign: TextAlign.center,
                  style: theme.textStyle.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w700),
                ),
              ),
              step(TrWords.rptNextYear.tr(), AppIcons.right, canNext, 1),
            ],
          ),
          10.h.height,
          Expanded(
            child: Stack(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 6.w,
                  children: [
                    for (var m = 0; m < 12; m++)
                      Expanded(
                        child: _Bar(
                          label: _short(m),
                          value: o == null ? null : values[m],
                          fraction: top == 0 ? 0 : values[m] / top,
                          current: year == now.year && m == now.month - 1,
                          future: year == now.year && m > now.month - 1,
                          loadingFraction: const [
                            0.46,
                            0.52,
                            0.62,
                            0.56,
                            0.69,
                            0.58,
                            0.71,
                            0.65,
                            0.88,
                            0.81,
                            1.0,
                            0.06,
                          ][m],
                        ),
                      ),
                  ],
                ),
                if (empty)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: Align(
                      alignment: const Alignment(0, -0.35),
                      child: Text(TrWords.rptNoData.tr(), style: theme.cardSubtitle.copyWith(fontSize: 14.sp)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Short month name, first letter capitalized ("Yan", "Fev"…).
  static String _short(int m) {
    final name = [
      TrWords.ms1, TrWords.ms2, TrWords.ms3, TrWords.ms4, TrWords.ms5, TrWords.ms6, //
      TrWords.ms7, TrWords.ms8, TrWords.ms9, TrWords.ms10, TrWords.ms11, TrWords.ms12,
    ][m].tr();
    return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
  }
}

/// One column of the chart: the count over a bar over the month name.
class _Bar extends StatelessWidget {
  /// Month name under the bar.
  final String label;

  /// Count of the month; null while loading.
  final int? value;

  /// Height of the bar against the tallest one (0–1).
  final double fraction;

  /// True for the month we are in.
  final bool current;

  /// True for a month that has not come yet.
  final bool future;

  /// Height of the shimmering stand-in while loading.
  final double loadingFraction;

  /// Builds the column.
  const _Bar({
    required this.label,
    required this.value,
    required this.fraction,
    required this.current,
    required this.future,
    required this.loadingFraction,
  });

  @override
  Widget build(BuildContext context) {
    final loading = value == null;
    final radius = BorderRadius.only(
      topLeft: 6.circularRadius,
      topRight: 6.circularRadius,
      bottomLeft: 3.circularRadius,
      bottomRight: 3.circularRadius,
    );
    Color mix(double a) => Color.alphaBlend(theme.primary.withValues(alpha: a), theme.cardColor);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 5.h,
      children: [
        Text(
          loading ? ' ' : (future ? '–' : '${value!}'),
          style: theme.textStyle.copyWith(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            color: current ? theme.primary : (future ? theme.grayText : theme.textSecondary),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final f = loading ? loadingFraction : (future ? 0.06 : (fraction < 0.04 ? 0.04 : fraction));
              return Align(
                alignment: Alignment.bottomCenter,
                child: loading
                    ? Shimmer.fromColors(
                        baseColor: theme.cardColorLight,
                        highlightColor: Color.lerp(theme.cardColor, theme.cardColorLight, 0.4)!,
                        child: Container(
                          height: box.maxHeight * f,
                          decoration: BoxDecoration(color: theme.cardColorLight, borderRadius: radius),
                        ),
                      )
                    : Container(
                        height: box.maxHeight * f,
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          color: (future || value == 0) ? theme.cardColorLight : null,
                          gradient: (future || value == 0)
                              ? null
                              : LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: current
                                      ? [theme.primary.withValues(alpha: 0.85), theme.primary]
                                      : [mix(0.32), mix(0.14)],
                                ),
                          boxShadow: current
                              ? [
                                  BoxShadow(
                                    color: theme.primary.withValues(alpha: 0.35),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                    spreadRadius: -6,
                                  ),
                                ]
                              : null,
                        ),
                      ),
              );
            },
          ),
        ),
        Text(
          label,
          style: theme.textStyle.copyWith(
            fontSize: 11.sp,
            fontWeight: current ? FontWeight.w600 : FontWeight.w400,
            color: current ? theme.text : theme.grayText.withValues(alpha: future ? 0.6 : 1),
          ),
        ),
      ],
    );
  }
}
