import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/task_model.dart';
import 'package:eco_task/presentation/public/dialogs/photo_viewer.dart';
import 'package:eco_task/presentation/public/widgets/auth_image.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';

/// First card of the order page: the title, the description and, when the client attached photos, a row of square
/// thumbnails (the first three and a "+N" tile). A tap on a thumbnail opens the full-screen viewer on that photo.
class OrderHeadCard extends StatelessWidget {
  /// Order shown.
  final TaskModel task;

  /// Builds the card.
  const OrderHeadCard({super.key, required this.task});

  /// Thumbnails drawn before the "+N" tile.
  static const _shown = 3;

  @override
  Widget build(BuildContext context) {
    final images = task.images;
    final extra = images.length - _shown;
    return CardWidget(
      padding: EdgeInsets.all(16.w),
      decoration: theme.panelDecor.copyWith(borderRadius: 18.circular),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              style: theme.textStyle.copyWith(
                fontSize: 20.sp,
                height: 26 / 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
            if (task.description.isNotEmpty) ...[
              8.h.height,
              Text(
                task.description,
                style: theme.textStyle.copyWith(
                  height: 22 / 15,
                  fontWeight: FontWeight.w400,
                  color: theme.textSecondary,
                ),
              ),
            ],
            if (images.isNotEmpty) ...[
              14.h.height,
              Row(
                children: [
                  for (final (i, image) in images.take(_shown).indexed)
                    Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: GestureDetector(
                        onTap: () => PhotoViewer.show(context, count: images.length, initial: i, files: images),
                        child: SizedBox(
                          width: 72.w,
                          height: 72.w,
                          child: AuthImage(image.id, radius: 12.r),
                        ),
                      ),
                    ),
                  if (extra > 0)
                    Semantics(
                      button: true,
                      label: TrWords.coMorePhotos.tr(args: ['$extra']),
                      child: GestureDetector(
                        onTap: () => PhotoViewer.show(context, count: images.length, initial: _shown, files: images),
                        child: Container(
                          width: 72.w,
                          height: 72.w,
                          decoration: BoxDecoration(color: theme.cardColorLight, borderRadius: 12.circular),
                          alignment: Alignment.center,
                          child: Text(
                            '+$extra',
                            style: theme.textStyle.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: theme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
