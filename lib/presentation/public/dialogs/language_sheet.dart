import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/presentation/public/widgets/select_mark.dart';
import 'package:eco_task/presentation/public/widgets/setting_row.dart';

/// Language sheet: Uzbek, Russian and English as radio rows; choosing one switches the whole app at once and the
/// choice is remembered. Opened from the side menu.
class LanguageSheet extends StatelessWidget {
  /// Builds the sheet.
  const LanguageSheet({super.key});

  /// Each offered language: its code and its own name (always written in that language).
  static const _languages = [('uz', 'O‘zbekcha'), ('ru', 'Русский'), ('en', 'English')];

  /// Name of the language [context] currently shows, for the value shown in a menu row.
  static String currentName(BuildContext context) =>
      _languages.firstWhere((l) => l.$1 == context.locale.languageCode, orElse: () => _languages.first).$2;

  /// Opens the sheet.
  static Future<void> show(BuildContext context) => showBottomDialog<void>(const LanguageSheet(), context);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          TrWords.pfLangTitle.tr(),
          style: theme.textStyle.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700),
        ),
        4.h.height,
        for (final (i, (code, name)) in _languages.indexed)
          SettingRow(
            first: i == 0,
            inset: 0,
            icon: AppIcons.globe,
            title: name,
            bold: context.locale.languageCode == code,
            trailing: SelectMark(shape: SelectShape.circle, on: context.locale.languageCode == code),
            onTap: () {
              context.setLocale(Locale(code));
              Navigator.pop(context);
            },
          ),
      ],
    );
  }
}
