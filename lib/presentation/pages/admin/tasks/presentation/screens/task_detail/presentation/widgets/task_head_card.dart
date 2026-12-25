import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/presentation/public/dialogs/photo_viewer.dart';
import 'package:eco_task/presentation/public/widgets/auth_image.dart';

import '../../../../widgets/admin_task_card.dart';
import '../../../../widgets/task_card_frame.dart';

/// First card of the task page: the status-colored edge, the status name, the title, the description and up to four
/// square photos; the fourth is veiled with "+N" when there are more. A photo opens the viewer.
class TaskHeadCard extends StatelessWidget {
  /// Task drawn by the card.
  final TaskModel task;

  /// Builds the card.
  const TaskHeadCard({super.key, required this.task});

  /// Photos in the row.
  static const _shown = 4;

  /// One photo; [more] is the number of photos hidden behind it.
  Widget _photo(BuildContext context, int index, int more) => Semantics(
    button: true,
    label: more > 0 ? TrWords.coMorePhotos.tr(args: ['$more']) : null,
    child: GestureDetector(
      onTap: () => PhotoViewer.show(context, count: task.images.length, initial: index, files: task.images),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AuthImage(task.images[index].id, radius: 12.r),
            if (more > 0)
              Container(
                decoration: BoxDecoration(color: const Color(0x66000000), borderRadius: 12.circular),
                alignment: Alignment.center,
                child: Text(
                  '+$more',
                  style: theme.textStyle.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFFFFFFFF)),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final color = AdminStatus.color(task.status);
    final count = task.images.length;
    return TaskCardFrame(
      edge: color,
      padding: EdgeInsets.fromLTRB(20.w, 15.h, 17.w, 15.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7.w,
                height: 7.w,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              6.w.width,
              Text(
                AdminStatus.label(task.status),
                style: theme.textStyle.copyWith(
                  fontSize: 12.sp,
                  height: 16 / 12,
                  leadingDistribution: TextLeadingDistribution.even,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          8.h.height,
          Text(
            task.title,
            style: theme.textStyle.copyWith(
              fontSize: 19.sp,
              height: 25 / 19,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.19,
            ),
          ),
          if (task.description.isNotEmpty) ...[
            6.h.height,
            Text(
              task.description,
              style: theme.textStyle.copyWith(
                fontSize: 14.sp,
                height: 20 / 14,
                leadingDistribution: TextLeadingDistribution.even,
                fontWeight: FontWeight.w400,
                color: theme.textSecondary,
              ),
            ),
          ],
          if (count > 0) ...[
            12.h.height,
            Row(
              spacing: 8.w,
              children: [
                // Always four places, so one photo is not stretched over the card.
                for (var i = 0; i < _shown; i++)
                  Expanded(
                    child: i < count
                        ? _photo(context, i, i == _shown - 1 ? count - _shown : 0)
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
