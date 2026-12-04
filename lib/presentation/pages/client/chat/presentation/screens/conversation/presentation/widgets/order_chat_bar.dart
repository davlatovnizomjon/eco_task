import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';

/// Top bar of the order chat: the back chevron and "Chat" over the order code. No avatars: the responsible people are
/// listed on the order page.
class OrderChatBar extends StatelessWidget {
  /// Code of the order, e.g. `ECO-2041`; empty when unknown.
  final String code;

  /// Builds the bar.
  const OrderChatBar({super.key, required this.code});

  @override
  Widget build(BuildContext context) {
    return InnerBar(
      center: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            TrWords.coChat.tr(),
            style: theme.textStyle.copyWith(fontSize: 16.sp, height: 20 / 16, fontWeight: FontWeight.w600),
          ),
          if (code.isNotEmpty) Text(code, style: theme.cardSubtitle.copyWith(fontSize: 12.sp)),
        ],
      ),
    );
  }
}
