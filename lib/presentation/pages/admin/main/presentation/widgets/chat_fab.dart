import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// The admin's round "general chat" button (design `.chatfab`): a 58 px green gradient disc at the bottom right with the
/// chat glyph and a white unread pill, two expanding rings and a short wiggle of the glyph every 2.4 s. The motion stops
/// when the system asks for reduced animation.
class ChatFab extends StatefulWidget {
  /// Reactive unread counter; the pill is hidden at 0.
  final ValueListenable<int> unread;

  /// Called when the button is tapped.
  final VoidCallback onTap;

  /// Builds the button.
  const ChatFab({super.key, required this.unread, required this.onTap});

  @override
  State<ChatFab> createState() => _ChatFabState();
}

/// Runs the 2.4 s loop that drives the rings, the wiggle and the pill's pop.
class _ChatFabState extends State<ChatFab> with SingleTickerProviderStateMixin {
  /// Loop controller (0..1 over 2.4 s).
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  /// Ring green and the disc's gradient ends.
  static const _light = Color(0xFF2FAE62);
  static const _dark = Color(0xFF0F6234);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _loop.stop();
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  /// Glyph rotation in radians at loop time [t]: still for 70 %, then a decaying wiggle.
  static double _wiggle(double t) {
    const keys = <(double, double)>[(0.70, 0), (0.76, -12), (0.82, 10), (0.88, -6), (0.94, 3), (1.0, 0)];
    if (t < keys.first.$1) return 0;
    for (var i = 1; i < keys.length; i++) {
      if (t <= keys[i].$1) {
        final (t0, a0) = keys[i - 1];
        final (t1, a1) = keys[i];
        return (a0 + (a1 - a0) * (t - t0) / (t1 - t0)) * math.pi / 180;
      }
    }
    return 0;
  }

  /// Scale of the unread pill at loop time [t]: 1, up to 1.18 at 80 %, back to 1 at the end.
  static double _pop(double t) {
    if (t < 0.7 || t >= 1) return 1;
    return t <= 0.8 ? 1 + 0.18 * (t - 0.7) / 0.1 : 1.18 - 0.18 * (t - 0.8) / 0.2;
  }

  @override
  Widget build(BuildContext context) {
    final size = 58.w;
    return Semantics(
      button: true,
      label: TrWords.admNavChat.tr(),
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: AnimatedBuilder(
            animation: _loop,
            builder: (context, _) {
              final t = _loop.value;

              /// True when the system asked for reduced motion: both rings then rest on the disc's edge.
              final still = MediaQuery.disableAnimationsOf(context);
              return Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_light, _dark],
                      ),
                      boxShadow: [
                        BoxShadow(offset: const Offset(0, 8), blurRadius: 18, color: _dark.withValues(alpha: 0.30)),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Transform.rotate(
                      angle: _wiggle(t),
                      alignment: const Alignment(0, 0.6),
                      child: AppIcon(AppIcons.bubble, size: 26.sp, color: const Color(0xFFFFFFFF)),
                    ),
                  ),
                  // Two rings, the second half a loop behind the first; as in the design it passes over the pill.
                  _ring(size, still ? 0 : t),
                  Positioned(
                    top: -3.h,
                    right: -3.w,
                    child: ValueListenableBuilder<int>(
                      valueListenable: widget.unread,
                      builder: (context, count, _) => count == 0
                          ? const SizedBox.shrink()
                          : Transform.scale(
                              scale: _pop(t),
                              child: Container(
                                constraints: BoxConstraints(minWidth: 22.w),
                                height: 22.w,
                                padding: EdgeInsets.symmetric(horizontal: 6.w),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFFFF),
                                  borderRadius: 11.circular,
                                  boxShadow: const [
                                    BoxShadow(offset: Offset(0, 2), blurRadius: 6, color: Color(0x26000000)),
                                  ],
                                ),
                                child: Text(
                                  count > 99 ? '99+' : '$count',
                                  style: theme.textStyle.copyWith(
                                    fontSize: 12.sp,
                                    height: 1,
                                    fontWeight: FontWeight.w800,
                                    color: _dark,
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                  _ring(size, still ? 0 : (t + 0.5) % 1),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// One expanding ring at loop position [p]: scales 1 → 1.55 while fading from 55 % to 0.
  Widget _ring(double size, double p) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.55 * (1 - p),
        child: Transform.scale(
          scale: 1 + 0.55 * p,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _light, width: 2),
            ),
          ),
        ),
      ),
    );
  }
}
