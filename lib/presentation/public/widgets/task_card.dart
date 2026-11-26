import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/domain/common/enums/task_status.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/utils/formatters/date_formatter.dart';
import 'package:eco_task/utils/formatters/money_formatter.dart';

import 'app_icon.dart';
import 'status_chip.dart';

/// Summary card of one task (an order, for a client), the same for every role: a colored accent on the left edge, the
/// code with the status pill, the title (one line), the short address and the date on their own lines and, under a
/// hairline, the price ("Narxi"). The accent and the pill share one color family; a long title or address ends in “…”.
/// The price row is drawn only when the task carries a price — roles that may not see money get none.
class TaskCard extends StatelessWidget {
  /// Task drawn by the card.
  final TaskModel task;

  /// Tap handler.
  final VoidCallback onTap;

  /// Builds the card.
  const TaskCard({super.key, required this.task, required this.onTap});

  /// Color family of the accent and the pill: a canceled task reads as red, not as neutral.
  static StatusTone toneOf(TaskStatus status) => status == TaskStatus.canc ? StatusTone.error : status.tone;

  /// `Chilonzor tumani, 9-kvartal, 14-uy` → `Chilonzor, 9-kvartal`: the first two parts without the word "tumani".
  static String shortAddress(String address) => address
      .split(',')
      .map((p) => p.trim().replaceAll(RegExp(r'\s+tumani$'), ''))
      .where((p) => p.isNotEmpty)
      .take(2)
      .join(', ');

  /// Date line of [task]: `Bugun, 15:00`, or just the day when no time was picked.
  static String whenOf(TaskModel task) => DateFormatter.due(task.due, withTime: task.hasTime);

  @override
  Widget build(BuildContext context) {
    final tone = toneOf(task.status);
    final place = shortAddress(task.address);
    return Material(
      color: theme.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: 18.circular,
        side: BorderSide(color: theme.line),
      ),
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4.w, color: tone.color),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12.w, 14.h, 14.w, 14.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task.code,
                              style: theme.textStyle.copyWith(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.4,
                                color: theme.grayText,
                              ),
                            ),
                          ),
                          StatusChip(label: task.status.title, tone: tone, icon: task.status.icon, compact: true),
                        ],
                      ),
                      8.h.height,
                      Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textStyle.copyWith(fontSize: 17.sp, height: 23 / 17, fontWeight: FontWeight.w600),
                      ),
                      8.h.height,
                      if (place.isNotEmpty) ...[
                        _Meta(icon: AppIcons.pin, text: place),
                        4.h.height,
                      ],
                      _Meta(icon: AppIcons.cal, text: whenOf(task)),
                      if (task.reward > 0) ...[
                        12.h.height,
                        Container(
                          padding: EdgeInsets.only(top: 10.h),
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: theme.line, width: 0.5)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  TrWords.coPrice.tr(),
                                  style: theme.textStyle.copyWith(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w400,
                                    color: theme.textSecondary,
                                  ),
                                ),
                              ),
                              Text(
                                MoneyFormatter.amount(task.reward, task.currency),
                                style: theme.textStyle.copyWith(
                                  fontSize: 16.sp,
                                  height: 20 / 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small glyph with one line of secondary text (ellipsized), used for the address and the date of a
/// [TaskCard].
class _Meta extends StatelessWidget {
  /// Glyph asset.
  final String icon;

  /// Text next to the glyph.
  final String text;

  /// Builds the pair.
  const _Meta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIcon(icon, size: 16.sp, color: theme.textSecondary),
        5.w.width,
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textStyle.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w400, color: theme.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// Loading state of [TaskCard]: [count] shimmering placeholder cards with the same frame (left edge, code and pill line,
/// title line, address and date lines, hairline and price row), shown while a list of tasks loads. Only the blocks
/// shimmer: the sweep recolors everything inside it, so the card frame stays outside.
class TaskCardSkeleton extends StatelessWidget {
  /// How many placeholder cards to draw.
  final int count;

  /// Builds the placeholders.
  const TaskCardSkeleton({super.key, this.count = 5});

  /// Title line widths as a share of the card width, so the cards do not look identical.
  static const _titleWidths = [0.70, 0.85, 0.60];

  /// Widths of the address and date lines of each placeholder card.
  static const _metaWidths = [(150.0, 110.0), (170.0, 100.0), (140.0, 115.0)];

  @override
  Widget build(BuildContext context) {
    Widget block(double? width, double height, double radius) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: theme.cardColorLight, borderRadius: radius.circular),
    );
    // A line slot of [height] logical pixels with [child] centred vertically at the left.
    Widget line(Widget child, double height) =>
        SizedBox(height: height.h, child: Align(alignment: Alignment.centerLeft, child: child));
    return Semantics(
      label: TrWords.coLoadingA11y.tr(),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        // The gap between the app bar and the first card is 12 (the lists pad 4 and RefreshList adds 8): the placeholders
        // start there too, so they land exactly where the real cards will.
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
        itemCount: count,
        separatorBuilder: (_, _) => 12.h.height,
        itemBuilder: (_, i) => Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: 18.circular,
            border: Border.all(color: theme.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4.w, color: theme.line),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(12.w, 14.h, 14.w, 14.h),
                    // Only the blocks shimmer: the sweep recolors everything inside it, so the card frame stays outside.
                    child: Shimmer.fromColors(
                      baseColor: theme.cardColorLight,
                      highlightColor: theme.cardColor,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [block(76.w, 16.h, 8), block(84.w, 24.h, 12)],
                          ),
                          8.h.height,
                          // Each line sits in a slot as tall as the real text line, so the blocks land on the real content.
                          line(
                            FractionallySizedBox(
                              widthFactor: _titleWidths[i % _titleWidths.length],
                              child: block(null, 20.h, 8),
                            ),
                            23,
                          ),
                          8.h.height,
                          line(block(_metaWidths[i % _metaWidths.length].$1.w, 14.h, 8), 18),
                          4.h.height,
                          line(block(_metaWidths[i % _metaWidths.length].$2.w, 14.h, 8), 18),
                          12.h.height,
                          Container(
                            padding: EdgeInsets.only(top: 10.h),
                            decoration: BoxDecoration(
                              border: Border(top: BorderSide(color: theme.line, width: 0.5)),
                            ),
                            child: SizedBox(
                              height: 20.h,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [block(44.w, 14.h, 8), block(104.w, 18.h, 8)],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
