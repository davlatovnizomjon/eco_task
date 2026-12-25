import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

/// Bottom sheet drawn as a card floating 12 px from the side edges and [bottomGap] from the bottom one (boards 1.3, 1.11): a light scrim, a translucent
/// handle above the card and 16 px corners.
class FloatingSheet extends StatelessWidget {
  /// Content of the card, up to its edges.
  final Widget child;

  /// Builds the card; use [show].
  const FloatingSheet({super.key, required this.child});

  /// Space between the card and the bottom edge of the screen. On iOS it is 24, twice the boards' (the owner's
  /// decision); elsewhere the system navigation bar is added to the 12 px.
  static double bottomGap(BuildContext context) {
    final system = MediaQuery.of(context).padding.bottom;
    return Theme.of(context).platform == TargetPlatform.iOS ? 24.h : 12.h + system;
  }

  /// Opens [child] in the card; completes with whatever it pops.
  static Future<T?> show<T>(BuildContext context, Widget child) => showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0xFF08120C).withValues(alpha: 0.3),
    elevation: 0,
    builder: (_) => FloatingSheet(child: child),
  );

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          12.w,
          0,
          12.w,
          // Rides on the keyboard while a field of the sheet is focused.
          keyboard > 0 ? 12.h + keyboard : bottomGap(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 5.h,
              decoration: BoxDecoration(color: const Color(0x80FFFFFF), borderRadius: 3.circular),
            ),
            7.h.height,
            Flexible(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: 16.circular,
                  boxShadow: const [BoxShadow(offset: Offset(0, 12), blurRadius: 32, color: Color(0x2E08120C))],
                ),
                // A Material of its own, so the rows' splashes are painted on the card.
                child: Material(
                  color: theme.cardColor,
                  borderRadius: 16.circular,
                  clipBehavior: Clip.antiAlias,
                  child: SizedBox(width: double.infinity, child: child),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
