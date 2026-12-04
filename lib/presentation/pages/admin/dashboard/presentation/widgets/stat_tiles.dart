import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/infrastructure/dto/models/dashboard_summary.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';
import 'package:eco_task/presentation/public/widgets/shimmer_box.dart';

/// The 2×2 grid of task counters: all, in progress, done and canceled.
class StatTiles extends StatelessWidget {
  /// Numbers shown; null while they load (the numbers shimmer).
  final DashboardSummary? summary;

  /// Opens the tasks tab.
  final VoidCallback onTap;

  /// Builds the grid.
  const StatTiles({super.key, required this.summary, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _Tile(AppIcons.board, StatusTone.primary, TrWords.admTileTotal, summary?.total, TrWords.admTileTotalD, onTap),
      _Tile(AppIcons.clock, StatusTone.warn, TrWords.admTileProg, summary?.inProgress, TrWords.admTileProgD, onTap),
      _Tile(AppIcons.checkc, StatusTone.primary, TrWords.admTileDone, summary?.completed, TrWords.admTileDoneD, onTap),
      _Tile(AppIcons.xc, StatusTone.error, TrWords.admTileCanc, summary?.canceled, TrWords.admTileCancD, onTap),
    ];
    return Column(
      spacing: 10.h,
      children: [
        for (var i = 0; i < tiles.length; i += 2)
          Row(
            spacing: 10.w,
            children: [
              Expanded(child: tiles[i]),
              Expanded(child: tiles[i + 1]),
            ],
          ),
      ],
    );
  }
}

/// One counter: glyph tile, a tinted tag, the number and its caption.
class _Tile extends StatelessWidget {
  /// Glyph asset.
  final String icon;

  /// Color family.
  final StatusTone tone;

  /// Translation key of the tag.
  final String tag;

  /// The number; null while it loads.
  final int? value;

  /// Translation key of the caption.
  final String caption;

  /// Tap handler.
  final VoidCallback onTap;

  /// Builds the tile.
  const _Tile(this.icon, this.tone, this.tag, this.value, this.caption, this.onTap);

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      onTap: onTap,
      padding: 10.w.all,
      decoration: theme.panelDecor.copyWith(borderRadius: 16.circular),
      child: Row(
        children: [
          AppIcon.tile(icon, tone: tone, size: 36),
          10.w.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  decoration: BoxDecoration(color: tone.color.withValues(alpha: 0.12), borderRadius: 6.circular),
                  child: Text(
                    tag.tr(),
                    style: theme.textStyle.copyWith(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: tone.color),
                  ),
                ),
                if (value == null)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 3.h),
                    child: ShimmerBox(width: 48, height: 18),
                  )
                else
                  Text(
                    '$value',
                    style: theme.textStyle.copyWith(
                      fontSize: 19.sp,
                      height: 24 / 19,
                      fontWeight: FontWeight.w700,
                      color: value == 0 ? theme.grayText : theme.text,
                    ),
                  ),
                Text(
                  caption.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w400,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
