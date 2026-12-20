import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// A page that rises from the bottom edge while fading in, and sinks back the same way when closed.
class RisingPage extends CustomTransitionPage<void> {
  /// Builds the page around [child].
  const RisingPage({required super.child, super.key, super.name})
    : super(
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 320),
        transitionsBuilder: _rise,
      );

  /// Slides the page up and fades it in along [animation].
  static Widget _rise(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    /// Fast at the start, settling softly; mirrored on the way out.
    final eased = CurveTween(curve: Curves.easeOutCubic).animate(animation);
    return SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(eased),
      child: FadeTransition(opacity: Tween(begin: 0.4, end: 1.0).animate(eased), child: child),
    );
  }
}
