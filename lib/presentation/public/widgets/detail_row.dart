import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

import 'app_icon.dart';

/// One line of a details card: a gray glyph, a gray label and the value at the right edge. Put several inside a
/// `CardWidget(padding: horizontal 16, vertical 4)`; every row but the [first] draws a hairline above itself, and a
/// tappable row ends with a chevron.
class DetailRow extends StatelessWidget {
  /// SVG asset of the leading glyph.
  final String icon;

  /// Gray caption of the row.
  final String label;

  /// Value text; ignored when [trailing] is given.
  final String? value;

  /// True to draw [value] bold (the deadline, the client).
  final bool bold;

  /// Small tinted remark after the value ("· 4 soat").
  final String? note;

  /// Widget drawn instead of [value] (a status chip, photo thumbnails).
  final Widget? trailing;

  /// Tap handler; a tappable row shows a chevron.
  final VoidCallback? onTap;

  /// True for the first row of a card — it draws no hairline.
  final bool first;

  /// True when [onTap] only serves to read the whole [value]: a value that fits the line leaves the row inert, with
  /// no chevron.
  final bool tapOnlyWhenClipped;

  /// False to react to a tap without any press or hover effect.
  final bool splash;

  /// Builds the row.
  const DetailRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.bold = false,
    this.note,
    this.trailing,
    this.onTap,
    this.first = false,
    this.tapOnlyWhenClipped = false,
    this.splash = true,
  });

  /// Width [text] takes on one line in [style], with the ambient text style and scaling.
  static double _widthOf(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  /// Style of [value].
  TextStyle get _valueStyle => theme.textStyle.copyWith(fontWeight: bold ? FontWeight.w700 : FontWeight.w400);

  @override
  Widget build(BuildContext context) {
    if (!tapOnlyWhenClipped) return _row(context, onTap);
    return LayoutBuilder(
      builder: (context, constraints) {
        // What is left for the value on a row without a chevron: the glyph, the label and both gaps are taken.
        final room = constraints.maxWidth - 20.sp - 8.w - _widthOf(context, label, theme.cardSubtitle) - 12.w;
        return _row(context, _widthOf(context, value ?? '', _valueStyle) > room ? onTap : null);
      },
    );
  }

  /// The row itself; [tap] null draws it inert, without a chevron.
  Widget _row(BuildContext context, VoidCallback? tap) {
    final row = Container(
      constraints: BoxConstraints(minHeight: 48.h),
      decoration: BoxDecoration(
        border: first ? null : Border(top: BorderSide(color: theme.line)),
      ),
      child: Row(
        children: [
          AppIcon(icon, color: theme.grayText),
          8.w.width,
          Text(label, style: theme.cardSubtitle),
          12.w.width,
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child:
                  trailing ??
                  Text(
                    value ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: _valueStyle,
                  ),
            ),
          ),
          if (note != null) ...[6.w.width, Text(note!, style: theme.cardSubtitle.copyWith(color: theme.warn))],
          if (tap != null) ...[8.w.width, AppIcon(AppIcons.right, size: 18.sp, color: theme.grayText)],
        ],
      ),
    );
    if (!splash) return GestureDetector(onTap: tap, behavior: HitTestBehavior.opaque, child: row);
    // Its own transparent Material: the card behind paints a background that would otherwise hide the press effect.
    return Material(
      type: MaterialType.transparency,
      child: InkWell(onTap: tap, borderRadius: 10.circular, child: row),
    );
  }
}
