import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

/// Two- or three-way segmented control used for in-screen tabs (read/unread, period, staff/clients): a soft track with
/// one raised thumb that slides to the selected segment. Labels never overflow: each is bounded and ellipsized.
class SegmentedTabs extends StatelessWidget {
  /// Labels of the segments, in order.
  final List<String> labels;

  /// Index of the selected segment.
  final int selected;

  /// Called with the tapped segment's index.
  final ValueChanged<int> onChanged;

  /// True for the filled look: a brand-green thumb with a white label on a gray track, 48 high with 15 px labels.
  final bool filled;

  /// Builds the control.
  const SegmentedTabs({super.key, required this.labels, required this.selected, required this.onChanged})
    : filled = false;

  /// Builds the filled control (the client's order history).
  const SegmentedTabs.filled({super.key, required this.labels, required this.selected, required this.onChanged})
    : filled = true;

  /// Duration of the thumb's slide and of the label colour fade.
  static const _slide = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    final count = labels.length;
    return Container(
      height: (filled ? 48 : 44).h,
      padding: 4.w.all,
      decoration: BoxDecoration(
        color: filled ? const Color(0xFF767680).withValues(alpha: 0.12) : theme.cardColorLight,
        borderRadius: (filled ? 12 : 14).circular,
      ),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            // The thumb: one tile that glides under the labels instead of each segment painting its own highlight.
            IgnorePointer(
              child: AnimatedAlign(
                duration: _slide,
                curve: Curves.easeOutCubic,
                alignment: Alignment(count < 2 ? 0 : -1 + 2 * selected / (count - 1), 0),
                child: Container(
                  width: box.maxWidth / count,
                  height: double.infinity,
                  decoration: filled
                      ? BoxDecoration(color: theme.primary, borderRadius: 9.circular)
                      : BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: 11.circular,
                          border: Border.all(color: theme.line, width: 0.5),
                          boxShadow: [
                            BoxShadow(
                              offset: const Offset(0, 2),
                              blurRadius: 6,
                              color: const Color(0xFF14281E).withValues(alpha: theme.dark ? 0.35 : 0.08),
                            ),
                          ],
                        ),
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < count; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onChanged(i),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: double.infinity,
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: AnimatedDefaultTextStyle(
                          duration: _slide,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textStyle.copyWith(
                            fontSize: (filled ? 15 : 14).sp,
                            fontWeight: filled && i != selected ? FontWeight.w500 : FontWeight.w600,
                            color: filled
                                ? (i == selected ? theme.onPrimary : theme.text)
                                : (i == selected ? theme.primary : theme.textSecondary),
                          ),
                          child: Text(labels[i]),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
