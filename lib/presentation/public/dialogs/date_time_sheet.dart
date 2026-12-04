import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';

/// The app's date-and-time picker (board 4.2): a title with a close button, three wheels (day, hour, minute), a line
/// naming the chosen moment and the "Tanlash" button.
///
/// Any screen opens it with one call:
/// `final moment = await DateTimeSheet.show(context, initial: current);`
/// It resolves to the chosen moment, or null when closed without choosing.
class DateTimeSheet extends StatefulWidget {
  /// Moment currently set; null starts on the day after [firstDay] at 10:00.
  final DateTime? initial;

  /// Headline; null shows "Sana va vaqt".
  final String? title;

  /// First day on the day wheel; null means today.
  final DateTime? firstDay;

  /// Last day on the day wheel; null means a year after [firstDay].
  final DateTime? lastDay;

  /// Distance between two minutes on the minute wheel; must divide 60.
  final int minuteStep;

  /// Builds the sheet body; prefer [show].
  const DateTimeSheet({super.key, this.initial, this.title, this.firstDay, this.lastDay, this.minuteStep = 15})
    : assert(minuteStep > 0 && 60 % minuteStep == 0);

  /// Opens the sheet; resolves to the chosen moment, or null when closed.
  static Future<DateTime?> show(
    BuildContext context, {
    DateTime? initial,
    String? title,
    DateTime? firstDay,
    DateTime? lastDay,
    int minuteStep = 15,
  }) => showBottomDialog<DateTime>(
    DateTimeSheet(initial: initial, title: title, firstDay: firstDay, lastDay: lastDay, minuteStep: minuteStep),
    context,
    // Board 4.2: 24 px corners and a 40 px handle; every block pads its own sides.
    padding: EdgeInsets.only(top: 12.h),
    handleWidth: 40,
    radius: 24,
    barrierColor: const Color(0x380A140F),
  );

  @override
  State<DateTimeSheet> createState() => _DateTimeSheetState();
}

/// Holds what the three wheels point at.
class _DateTimeSheetState extends State<DateTimeSheet> {
  /// Day at the top of the day wheel, time stripped.
  late final DateTime _first = DateUtils.dateOnly(widget.firstDay ?? DateTime.now());

  /// Number of days on the day wheel. Counted in UTC so a clock change cannot lose a day.
  late final int _days =
      math.max(0, _between(_first, widget.lastDay ?? DateTime(_first.year + 1, _first.month, _first.day))) + 1;

  /// Minutes offered on the minute wheel.
  late final List<int> _minutes = [for (var m = 0; m < 60; m += widget.minuteStep) m];

  /// Chosen day as its position on the day wheel.
  late int _day = (widget.initial == null ? 1 : _between(_first, widget.initial!)).clamp(0, _days - 1);

  /// Chosen hour.
  late int _hour = widget.initial?.hour ?? 10;

  /// Chosen minute as its position on the minute wheel (an off-step minute goes to the step before it).
  late int _minute = (widget.initial?.minute ?? 0) ~/ widget.minuteStep;

  /// Scroll position of the day wheel.
  late final _dayWheel = FixedExtentScrollController(initialItem: _day);

  /// Scroll position of the hour wheel.
  late final _hourWheel = FixedExtentScrollController(initialItem: _hour);

  /// Scroll position of the minute wheel.
  late final _minuteWheel = FixedExtentScrollController(initialItem: _minute);

  /// Whole calendar days from [a] to [b].
  static int _between(DateTime a, DateTime b) =>
      DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

  /// The day at position [index] of the day wheel.
  DateTime _dayAt(int index) => DateTime(_first.year, _first.month, _first.day + index);

  /// The moment the wheels point at.
  DateTime get _moment {
    final day = _dayAt(_day);
    return DateTime(day.year, day.month, day.day, _hour, _minutes[_minute]);
  }

  /// Two digits, as on a clock.
  static String _two(int value) => value.toString().padLeft(2, '0');

  @override
  void dispose() {
    _dayWheel.dispose();
    _hourWheel.dispose();
    _minuteWheel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moment = _moment;
    final fade = theme.dialogBackground;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 0, 8.w, 8.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title ?? TrWords.coWhenTitle.tr(),
                    style: theme.textStyle.copyWith(fontSize: 18.sp, height: 24 / 18, fontWeight: FontWeight.w700),
                  ),
                ),
                Semantics(
                  button: true,
                  label: TrWords.coSheetClose.tr(),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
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
          ),
          Container(
            height: 200.h,
            margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 20.h),
            child: Stack(
              children: [
                // The band behind the chosen row, across all three wheels.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 80.h,
                  height: 40.h,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: theme.cardColorLight, borderRadius: 10.circular),
                  ),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Row(
                      spacing: 8.w,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _wheel(
                            controller: _dayWheel,
                            count: _days,
                            selected: _day,
                            loops: false,
                            alignment: Alignment.centerRight,
                            label: (i) {
                              final day = _dayAt(i);
                              return '${DateFormatter.weekdayMedium(day)}, ${DateFormatter.dayShort(day)}';
                            },
                            onChanged: (i) => _day = i,
                          ),
                        ),
                        Expanded(
                          child: _wheel(
                            controller: _hourWheel,
                            count: 24,
                            selected: _hour,
                            label: _two,
                            onChanged: (i) => _hour = i,
                          ),
                        ),
                        Text(
                          ':',
                          style: theme.textStyle.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w600),
                        ),
                        Expanded(
                          child: _wheel(
                            controller: _minuteWheel,
                            count: _minutes.length,
                            selected: _minute,
                            label: (i) => _two(_minutes[i]),
                            onChanged: (i) => _minute = i,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Rows fade into the sheet towards the top and the bottom.
                for (final top in const [true, false])
                  Positioned(
                    left: 0,
                    right: 0,
                    top: top ? 0 : null,
                    bottom: top ? null : 0,
                    height: 70.h,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: top ? Alignment.topCenter : Alignment.bottomCenter,
                            end: top ? Alignment.bottomCenter : Alignment.topCenter,
                            colors: [fade, fade.withValues(alpha: 0)],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
            child: Text.rich(
              TextSpan(
                text: '${TrWords.coWhenPicked.tr()}: ',
                children: [
                  TextSpan(
                    text: '${DateFormatter.weekdayDay(moment)} · ${DateFormatter.time(moment)}',
                    style: TextStyle(color: theme.text, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: theme.cardSubtitle.copyWith(fontSize: 14.sp, color: theme.textSecondary),
            ),
          ),
          Padding(
            // 34 under the button as on the board; elsewhere than iOS the system navigation bar is added.
            padding: EdgeInsets.fromLTRB(
              16.w,
              0,
              16.w,
              34.h + (Theme.of(context).platform == TargetPlatform.iOS ? 0 : MediaQuery.of(context).viewPadding.bottom),
            ),
            child: PrimaryButton(
              text: TrWords.coWhenPick.tr(),
              height: 52.h,
              decoration: BoxDecoration(color: theme.primary, borderRadius: 14.circular),
              textStyle: theme.textStyle.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w600, color: theme.onPrimary),
              onPressed: () => Navigator.pop(context, _moment),
            ),
          ),
        ],
      ),
    );
  }

  /// One wheel of [count] rows: the [selected] row is large and bold, the rows around it smaller and paler.
  Widget _wheel({
    required FixedExtentScrollController controller,
    required int count,
    required int selected,
    required String Function(int index) label,
    required ValueChanged<int> onChanged,
    bool loops = true,
    Alignment alignment = Alignment.center,
  }) {
    // One row, styled by its distance from the chosen one (the short way round on a looping wheel).
    Widget row(int index) {
      var away = (index - selected).abs();
      if (loops) away = math.min(away, count - away);
      return Align(
        alignment: alignment,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Opacity(
            opacity: away == 0 ? 1 : (away == 1 ? 0.55 : 0.25),
            child: Text(
              label(index),
              maxLines: 1,
              style: theme.textStyle.copyWith(
                fontSize: away == 0 ? 20.sp : (away == 1 ? 18.sp : 16.sp),
                fontWeight: away == 0 ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      );
    }

    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 40.h,
      diameterRatio: 1.5,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: (index) {
        HapticFeedback.selectionClick();
        setState(() => onChanged(index % count));
      },
      childDelegate: loops
          ? ListWheelChildLoopingListDelegate(children: [for (var i = 0; i < count; i++) row(i)])
          : ListWheelChildBuilderDelegate(childCount: count, builder: (_, i) => row(i)),
    );
  }
}
