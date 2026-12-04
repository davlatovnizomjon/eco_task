import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';

import 'user_avatar.dart';

/// Overlapping avatars of several people with a "+N" tail after three.
class AvatarStack extends StatelessWidget {
  /// People to draw.
  final List<UserRef> users;

  /// Diameter of each avatar; defaults to 24.w.
  final double? size;

  /// Builds the stack.
  const AvatarStack(this.users, {super.key, this.size});

  @override
  Widget build(BuildContext context) {
    final diameter = size ?? 24.w;
    final shown = users.take(3).toList();
    final slots = shown.length + (users.length > 3 ? 1 : 0);
    // Each avatar overlaps the previous one by 10 of 36; the first one lies on top.
    final step = diameter * 0.72;
    // A 2 px ring in the card color, painted outside the circle so it takes no room.
    final ring = BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: theme.cardColor, spreadRadius: 2)],
    );
    return SizedBox(
      height: diameter,
      width: diameter + (slots - 1) * step,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Painted from the end, so that each avatar covers the one after it.
          if (users.length > 3)
            Positioned(
              left: 3 * step,
              child: Container(
                width: diameter,
                height: diameter,
                alignment: Alignment.center,
                decoration: ring.copyWith(color: theme.cardColorLight),
                child: Text(
                  '+${users.length - 3}',
                  style: theme.badgeText.copyWith(
                    fontSize: diameter / 3,
                    fontWeight: FontWeight.w700,
                    color: theme.textSecondary,
                  ),
                ),
              ),
            ),
          for (var i = shown.length - 1; i >= 0; i--)
            Positioned(
              left: i * step,
              child: DecoratedBox(
                decoration: ring,
                child: UserAvatar(shown[i], size: diameter),
              ),
            ),
        ],
      ),
    );
  }
}
