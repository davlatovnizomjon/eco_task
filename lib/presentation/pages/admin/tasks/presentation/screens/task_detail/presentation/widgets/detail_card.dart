import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

/// White card of the task page: a hairline border and 18 px corners, with the press effect above the surface.
class DetailCard extends StatelessWidget {
  /// Space around [child], without the border.
  final EdgeInsets padding;

  /// Tap handler; null for a card that opens nothing.
  final VoidCallback? onTap;

  /// Content of the card.
  final Widget child;

  /// Builds the card.
  const DetailCard({super.key, this.padding = EdgeInsets.zero, this.onTap, required this.child});

  @override
  Widget build(BuildContext context) => Material(
    color: theme.cardColor,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: 18.circular,
      side: BorderSide(color: theme.line),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding + 1.0.all, child: child),
    ),
  );
}
