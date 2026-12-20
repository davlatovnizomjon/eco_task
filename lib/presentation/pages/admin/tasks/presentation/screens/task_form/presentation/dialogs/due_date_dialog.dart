import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/filter_pill.dart';
import 'package:eco_task/presentation/public/widgets/month_grid.dart';

/// "Sana va vaqt" sheet: a month calendar from today on, the time slots of the working day and the "Tanlash" button.
/// Pops with the chosen moment, or null when dismissed.
class DueDateDialog extends StatefulWidget {
  /// Moment currently set on the form; null when none was picked yet.
  final DateTime? initial;

  /// Builds the sheet body.
  const DueDateDialog({super.key, this.initial});

  /// Hours of the day offered as slots.
  static const slots = [9, 10, 11, 12, 14, 15, 16, 17];

  @override
  State<DueDateDialog> createState() => _DueDateDialogState();
}

/// Holds the draft day and hour before the user confirms.
class _DueDateDialogState extends State<DueDateDialog> {
  /// Day to open the calendar on: the current pick, else tomorrow.
  static DateTime _tomorrow() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  /// Chosen day, time stripped.
  late DateTime _day = widget.initial == null
      ? _tomorrow()
      : DateTime(widget.initial!.year, widget.initial!.month, widget.initial!.day);

  /// Chosen hour of the day.
  late int _hour = widget.initial != null && DueDateDialog.slots.contains(widget.initial!.hour)
      ? widget.initial!.hour
      : DueDateDialog.slots.first;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          TrWords.coWhenTitle.tr(),
          style: theme.textStyle.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700),
        ),
        10.h.height,
        MonthGrid(compact: true, selected: _day, firstDay: today, onSelect: (day) => setState(() => _day = day)),
        12.h.height,
        Text(TrWords.coWhenTime.tr(), style: theme.sectionLabel),
        8.h.height,
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final h in DueDateDialog.slots)
              FilterPill(
                label: '${h.toString().padLeft(2, '0')}:00',
                selected: _hour == h,
                onTap: () => setState(() => _hour = h),
              ),
          ],
        ),
        16.h.height,
        PrimaryButton(
          text: TrWords.coWhenPick.tr(),
          height: 52.h,
          onPressed: () => Navigator.pop(context, DateTime(_day.year, _day.month, _day.day, _hour)),
        ),
        8.h.height,
      ],
    );
  }
}
