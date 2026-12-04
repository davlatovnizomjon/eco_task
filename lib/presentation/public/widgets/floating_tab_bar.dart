import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier;
import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

import 'app_icon.dart';
import 'header_action.dart';

/// One destination of the [FloatingTabBar].
class TabBarItem {
  /// SVG asset of the glyph.
  final String icon;

  /// Short label under the glyph.
  final String label;

  /// Reactive unread counter shown as a badge; null for none.
  final ValueListenable<int>? badge;

  /// True for the highlighted round call-to-action slot.
  final bool cta;

  /// True to draw the glyph alone, without its label (the chat tab); [label] still names it for screen readers.
  final bool iconOnly;

  /// Describes a destination.
  const TabBarItem({required this.icon, required this.label, this.badge, this.cta = false, this.iconOnly = false});
}

/// The role shell's bottom navigation: a rounded bar floating above the content with a tinted pill behind the
/// selected item (one pill that slides between items) and a round green call-to-action slot.
class FloatingTabBar extends StatelessWidget {
  /// Destinations in display order.
  final List<TabBarItem> items;

  /// Index of the selected destination.
  final int selected;

  /// Called with the tapped index.
  final ValueChanged<int> onSelected;

  /// Builds the bar.
  const FloatingTabBar({super.key, required this.items, required this.selected, required this.onSelected});

  /// Height of the bar itself.
  static double get height => 64.h;

  /// Space a scrollable must reserve at its bottom so the last row clears the bar.
  static double inset(BuildContext context) => height + 20.h + MediaQuery.of(context).padding.bottom + 12.h;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 12.w,
      right: 12.w,
      bottom: 20.h + MediaQuery.of(context).padding.bottom * 0.4,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: 32.circular,
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 6),
              blurRadius: 24,
              color: const Color(0xFF14281E).withValues(alpha: theme.dark ? 0.4 : 0.12),
            ),
          ],
        ),
        // A frosted pill: the content blurs behind it and shows through its 86 % surface.
        child: ClipRRect(
          borderRadius: 32.circular,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.cardColor.withValues(alpha: 0.86),
                borderRadius: 32.circular,
                border: Border.all(color: theme.line, width: 0.5),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final slotWidth = box.maxWidth / items.length;
                    final valid = selected >= 0 && selected < items.length;
                    final onCta = valid && items[selected].cta;
                    return Stack(
                      children: [
                        // One highlight shared by all slots: it slides (and morphs between pill and circle) to the selected one.
                        Positioned.fill(
                          child: IgnorePointer(
                            child: AnimatedAlign(
                              duration: _slide,
                              curve: Curves.easeOutCubic,
                              alignment: Alignment(
                                items.length < 2 || !valid ? 0 : -1 + 2 * selected / (items.length - 1),
                                0,
                              ),
                              child: AnimatedOpacity(
                                duration: _slide,
                                opacity: valid ? 1 : 0,
                                child: AnimatedContainer(
                                  duration: _slide,
                                  curve: Curves.easeOutCubic,
                                  width: onCta ? 62.w : slotWidth - 2.w,
                                  height: onCta ? 62.w : 48.h,
                                  decoration: BoxDecoration(
                                    color: theme.primaryTint,
                                    borderRadius: (onCta ? 31.w : 24.h).circular,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            for (var i = 0; i < items.length; i++)
                              Expanded(
                                child: _TabButton(item: items[i], selected: i == selected, onTap: () => onSelected(i)),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Duration of the highlight's slide between two slots.
  static const _slide = Duration(milliseconds: 280);
}

/// One tappable slot of the [FloatingTabBar].
class _TabButton extends StatelessWidget {
  /// Destination drawn by this slot.
  final TabBarItem item;

  /// Whether the slot is the selected one.
  final bool selected;

  /// Called when the slot is tapped.
  final VoidCallback onTap;

  /// Builds the slot.
  const _TabButton({required this.item, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = selected ? theme.primary : theme.textSecondary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ValueListenableBuilder<int>(
        valueListenable: item.badge ?? ValueNotifier<int>(0),
        builder: (context, count, _) => Stack(
          alignment: Alignment.center,
          children: [
            if (item.cta)
              Container(
                width: 52.w,
                height: 52.w,
                decoration: BoxDecoration(
                  color: theme.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(offset: const Offset(0, 6), blurRadius: 16, color: theme.primary.withValues(alpha: 0.4)),
                  ],
                ),
                alignment: Alignment.center,
                child: AppIcon(item.icon, size: 26.sp, color: theme.onPrimary),
              )
            else
              // The glyph and label fade between the two colours while the highlight slides.
              TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: color),
                duration: FloatingTabBar._slide,
                builder: (context, tint, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIcon(item.icon, size: 26.sp, color: tint ?? color),
                    if (!item.iconOnly) ...[
                      2.h.height,
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textStyle.copyWith(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          color: tint ?? color,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            if (count > 0)
              Positioned(
                top: 4.h,
                left: 0,
                right: 0,
                child: Align(
                  alignment: const Alignment(0.35, 0),
                  child: CountBadge(count, ring: theme.cardColor),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
