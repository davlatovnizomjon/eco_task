import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// The search field of the admin's list (boards 1.1, 1.5–1.8): a 44 px rounded field that shows the magnifier and the
/// hint "Qidirish" while idle, only the caret and the hint with a 1.5 px green border while focused, and the typed text
/// with a round clear button once there is some.
class AdminSearchField extends StatefulWidget {
  /// Holds the typed text.
  final TextEditingController controller;

  /// Called on every edit.
  final ValueChanged<String> onChanged;

  /// Builds the field.
  const AdminSearchField({super.key, required this.controller, required this.onChanged});

  @override
  State<AdminSearchField> createState() => _AdminSearchFieldState();
}

/// Rebuilds the field when focus or the text changes.
class _AdminSearchFieldState extends State<AdminSearchField> {
  /// Focus of the inner text field.
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    widget.controller.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    _focus.dispose();
    super.dispose();
  }

  /// Redraws the border, the magnifier and the clear button.
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final typed = widget.controller.text.isNotEmpty;
    final active = _focus.hasFocus || typed;
    return Container(
      height: 44.h,
      padding: EdgeInsets.fromLTRB(12.w, 0, typed ? 8.w : 12.w, 0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: 12.circular,
        border: Border.all(color: active ? theme.primary : theme.line, width: active ? 1.5 : 1),
      ),
      child: Row(
        children: [
          if (!active) ...[AppIcon(AppIcons.search, size: 20.sp, color: theme.textSecondary), 8.w.width],
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              onChanged: widget.onChanged,
              textInputAction: TextInputAction.search,
              style: theme.textStyle.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w400),
              cursorColor: theme.primary,
              cursorWidth: 1.5,
              decoration: InputDecoration.collapsed(
                hintText: TrWords.admSearchHint.tr(),
                hintStyle: theme.textStyle.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: theme.grayText,
                ),
              ),
            ),
          ),
          if (typed)
            Semantics(
              button: true,
              label: TrWords.cClear.tr(),
              child: GestureDetector(
                onTap: () {
                  widget.controller.clear();
                  widget.onChanged('');
                },
                child: Container(
                  width: 22.w,
                  height: 22.w,
                  decoration: BoxDecoration(color: theme.grayText, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: AppIcon(AppIcons.x, size: 14.sp, color: theme.cardColor),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
