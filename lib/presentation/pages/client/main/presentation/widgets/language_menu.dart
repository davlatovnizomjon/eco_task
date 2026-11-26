import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// "Ilova tili" popup of the menu: a 200 px card with the three languages (flag and name); the chosen one is tinted and
/// carries a check mark. It opens next to the "Til" row, over a transparent layer that closes it on a tap. The app is
/// Uzbek (Latin) only for now, so choosing another language just closes the popup: nothing changes and the Uzbek row stays
/// the chosen one.
class LanguageMenu extends StatelessWidget {
  /// Top edge of the popup in logical pixels (the bottom of the row that opened it).
  final double top;

  /// Builds the popup.
  const LanguageMenu({super.key, required this.top});

  /// Opens the popup below [anchor] (the "Til" row).
  static Future<void> show(BuildContext anchor) {
    final box = anchor.findRenderObject()! as RenderBox;
    final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
    return showGeneralDialog<void>(
      context: anchor,
      barrierDismissible: true,
      barrierLabel: TrWords.coLangA11y.tr(),
      barrierColor: const Color(0x00000000),
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (_, _, _) => LanguageMenu(top: bottom + 4),
      transitionBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: top,
          left: 96.w,
          child: Semantics(
            label: TrWords.coLangA11y.tr(),
            child: Material(
              color: theme.cardColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: 16.circular,
                side: BorderSide(color: theme.line),
              ),
              child: Container(
                width: 200.w,
                padding: 4.w.all,
                decoration: BoxDecoration(
                  borderRadius: 16.circular,
                  boxShadow: const [BoxShadow(color: Color(0x2E0F1914), blurRadius: 36, offset: Offset(0, 14))],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Language(flag: AppIcons.flagUz, name: TrWords.coLangUz.tr(), selected: true),
                    2.h.height,
                    _Language(flag: AppIcons.flagUz, name: TrWords.coLangCyrl.tr(), selected: false),
                    2.h.height,
                    _Language(flag: AppIcons.flagRu, name: TrWords.coLangRu.tr(), selected: false),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One language of the popup: a 22×15 flag, the name (15 px bold) and, for the chosen one, a check mark.
class _Language extends StatelessWidget {
  /// SVG asset of the flag.
  final String flag;

  /// Name of the language, written in that language.
  final String name;

  /// True for the language in use.
  final bool selected;

  /// Builds the row.
  const _Language({required this.flag, required this.name, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? theme.primaryTint : Colors.transparent,
      borderRadius: 11.circular,
      child: InkWell(
        onTap: () => Navigator.pop(context),
        borderRadius: 11.circular,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
          child: Row(
            children: [
              // The flag keeps its own colors (SvgPicture, not AppIcon) and a hairline ring like in the design.
              Container(
                decoration: BoxDecoration(
                  borderRadius: 3.circular,
                  border: Border.all(color: const Color(0x1F000000)),
                ),
                clipBehavior: Clip.antiAlias,
                child: SvgPicture.asset(flag, width: 22.w, height: 15.w),
              ),
              12.w.width,
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w600),
                ),
              ),
              if (selected) AppIcon(AppIcons.check, size: 18.sp, color: theme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
