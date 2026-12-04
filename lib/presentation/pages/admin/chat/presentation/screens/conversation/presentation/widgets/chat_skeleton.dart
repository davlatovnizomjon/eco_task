import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:eco_task/constants/constants.dart';

/// Loading placeholder of the order chat (board 6.7): a day caption and shimmering message bubbles, mine at the right
/// and the others' at the left, standing at the bottom like a real thread.
class ChatSkeleton extends StatelessWidget {
  /// Builds the placeholder.
  const ChatSkeleton({super.key});

  /// Bubbles from top to bottom: whether it is mine, its width and its height.
  static const _bubbles = [
    (true, 220, 44),
    (false, 260, 64),
    (true, 150, 44),
    (false, 240, 44),
    (true, 200, 64),
    (false, 120, 44),
  ];

  /// One gray block; the shimmer sweeps its highlight over all of them.
  static Widget _block(double width, double height, BorderRadius radius) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(color: theme.cardColorLight, borderRadius: radius),
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: TrWords.coChatLoading.tr(),
      child: Shimmer.fromColors(
        baseColor: theme.cardColorLight,
        highlightColor: Color.lerp(theme.cardColor, theme.cardColorLight, 0.4)!,
        period: const Duration(milliseconds: 1400),
        // Reversed, so the newest bubble sits at the bottom and a short screen cuts the oldest instead of overflowing.
        child: ListView(
          reverse: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: 12.w.all,
          children: [
            for (final (mine, width, height) in _bubbles.reversed)
              Align(
                alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(top: 10.h),
                  child: _block(
                    width.w,
                    height.h,
                    BorderRadius.only(
                      topLeft: Radius.circular(18.r),
                      topRight: Radius.circular(18.r),
                      // The small corner points at the sender.
                      bottomLeft: Radius.circular(mine ? 18.r : 6.r),
                      bottomRight: Radius.circular(mine ? 6.r : 18.r),
                    ),
                  ),
                ),
              ),
            Center(child: _block(56.w, 22.h, 10.circular)),
          ],
        ),
      ),
    );
  }
}
