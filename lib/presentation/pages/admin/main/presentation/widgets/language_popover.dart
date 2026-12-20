import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// One language the app can show: its locale, its own name and the flag drawn before it.
class _Language {
  /// Locale handed to easy_localization (`uz-Cyrl` is the locale `uz` with the country slot `Cyrl`, which names the file).
  final Locale locale;

  /// Name written in that language.
  final String name;

  /// True for the Russian flag; false for the Uzbek one.
  final bool russian;

  /// Describes a language.
  const _Language(this.locale, this.name, {this.russian = false});
}

/// The drawer's language menu (design 4.3, `.popmenu.simple`): a small 200 px card that opens right under the "Til" row,
/// one flagged language per line separated by hairlines; the current one is bold with a green check. Choosing a language
/// switches the whole app at once and the choice is remembered (easy_localization).
class LanguagePopover {
  /// Static namespace; never instantiated.
  const LanguagePopover._();

  /// Offered languages in menu order.
  static const _languages = [
    _Language(Locale('uz'), 'O‘zbekcha'),
    _Language(Locale('uz', 'Cyrl'), 'Ўзбекча'),
    _Language(Locale('ru'), 'Русский', russian: true),
  ];

  /// The offered language [context] currently shows (Uzbek Latin when the saved locale is not offered).
  static _Language _current(BuildContext context) => _languages.firstWhere(
    (l) => l.locale == context.locale,
    orElse: () => _languages.firstWhere(
      (l) => l.locale.languageCode == context.locale.languageCode && l.locale.countryCode == null,
    ),
  );

  /// Name of the language [context] currently shows, for the value shown in the "Til" row.
  static String currentName(BuildContext context) => _current(context).name;

  /// Opens the menu under the widget that owns [anchor] (the "Til" row), right-aligned with it.
  static Future<void> show(BuildContext anchor) async {
    final box = anchor.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero);
    final screen = MediaQuery.of(anchor).size;
    final width = 200.w;
    final current = _current(anchor);
    final picked = await showMenu<_Language>(
      context: anchor,
      color: theme.cardColor,
      elevation: 8,
      shadowColor: const Color(0xFF0F1914).withValues(alpha: theme.dark ? 0.5 : 0.18),
      shape: RoundedRectangleBorder(
        borderRadius: 16.circular,
        side: BorderSide(color: theme.line),
      ),
      menuPadding: EdgeInsets.symmetric(vertical: 4.h),
      constraints: BoxConstraints.tightFor(width: width),
      position: RelativeRect.fromLTRB(
        origin.dx + box.size.width - width - 12.w,
        origin.dy + box.size.height - 4.h,
        screen.width - (origin.dx + box.size.width - 12.w),
        0,
      ),
      items: [
        for (final (i, language) in _languages.indexed) ...[
          if (i > 0) PopupMenuDivider(height: 1, thickness: 1, color: theme.line),
          PopupMenuItem<_Language>(
            value: language,
            height: 0,
            padding: EdgeInsets.zero,
            child: Container(
              constraints: BoxConstraints(minHeight: 44.h),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
              child: Row(
                children: [
                  _Flag(russian: language.russian),
                  10.w.width,
                  Expanded(
                    child: Text(
                      language.name,
                      style: theme.textStyle.copyWith(
                        fontSize: 15.sp,
                        fontWeight: language == current ? FontWeight.w600 : FontWeight.w500,
                        fontVariations: [FontVariation('wght', language == current ? 650 : 500)],
                      ),
                    ),
                  ),
                  if (language == current) AppIcon(AppIcons.check, size: 18.sp, color: theme.primary),
                ],
              ),
            ),
          ),
        ],
      ],
    );
    if (picked != null && picked != current && anchor.mounted) await anchor.setLocale(picked.locale);
  }
}

/// A 22 × 15 flag, drawn from the design's SVG: Uzbekistan (blue, white and green bands, crescent and stars) or Russia.
class _Flag extends StatelessWidget {
  /// True for the Russian flag.
  final bool russian;

  /// Builds the flag.
  const _Flag({required this.russian});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: 2.circular,
      child: CustomPaint(size: Size(22.w, 15.w), painter: russian ? const _RussianFlag() : const _UzbekFlag()),
    );
  }
}

/// Paints the Uzbek flag on a 30 × 20 grid scaled to the canvas.
class _UzbekFlag extends CustomPainter {
  /// Creates the painter.
  const _UzbekFlag();

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 30;
    Paint fill(int argb) => Paint()..color = Color(argb);
    canvas.drawRect(Rect.fromLTWH(0, 0, 30 * k, 20 * k), fill(0xFFFFFFFF));
    canvas.drawRect(Rect.fromLTWH(0, 0, 30 * k, 6.4 * k), fill(0xFF0099B5));
    canvas.drawRect(Rect.fromLTWH(0, 13.6 * k, 30 * k, 6.4 * k), fill(0xFF1EB53A));
    canvas.drawRect(Rect.fromLTWH(0, 6.4 * k, 30 * k, 0.6 * k), fill(0xFFCE1126));
    canvas.drawRect(Rect.fromLTWH(0, 13 * k, 30 * k, 0.6 * k), fill(0xFFCE1126));
    canvas.drawCircle(Offset(5 * k, 3.2 * k), 2.2 * k, fill(0xFFFFFFFF));
    canvas.drawCircle(Offset(5.9 * k, 3.2 * k), 1.9 * k, fill(0xFF0099B5));
    for (final y in const [1.6, 3.2, 4.8]) {
      for (final x in const [9.0, 10.6, 12.2]) {
        canvas.drawCircle(Offset(x * k, y * k), 0.45 * k, fill(0xFFFFFFFF));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Paints the Russian flag: white, blue and red bands.
class _RussianFlag extends CustomPainter {
  /// Creates the painter.
  const _RussianFlag();

  @override
  void paint(Canvas canvas, Size size) {
    final band = size.height / 3;
    const colors = [0xFFFFFFFF, 0xFF0039A6, 0xFFD52B1E];
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(Rect.fromLTWH(0, band * i, size.width, band), Paint()..color = Color(colors[i]));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
