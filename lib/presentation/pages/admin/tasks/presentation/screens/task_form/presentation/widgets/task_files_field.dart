import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/media_picker.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/file_attachment.dart';
import 'package:eco_task/presentation/public/dialogs/photo_viewer.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/app_loader.dart';
import 'package:eco_task/presentation/public/widgets/auth_image.dart';

import '../../bloc/bloc.dart';

/// "Rasmlar" field of the order form: a dashed camera tile that adds photos from the gallery followed by the
/// 72 px thumbnails of the photos already uploaded, each with a corner "x". Uploads happen at once; the form keeps the
/// ids.
class TaskFilesField extends StatelessWidget {
  /// Builds the field.
  const TaskFilesField({super.key});

  /// Opens the gallery straight away (several photos at once) and hands each to the bloc; a refused permission shows
  /// the error toast.
  Future<void> _pick(BuildContext context) async {
    final bloc = context.read<TaskFormBloc>();
    try {
      for (final photo in await MediaPicker.photos()) {
        if (!bloc.isClosed) bloc.add(TaskFormFilePicked(photo));
      }
    } catch (_) {
      if (context.mounted) showScreenResponse(context, const UnExpectedErrorResponse());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TaskFormBloc>();
    return BlocBuilder<TaskFormBloc, TaskFormState>(
      buildWhen: (a, b) => a.attachments != b.attachments || a.uploading != b.uploading || a.sending != b.sending,
      builder: (context, state) {
        final images = [
          for (final a in state.attachments)
            if (a.kind == FileKind.image) a,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(TrWords.coFPhotos.tr(), style: theme.fieldLabel),
            6.h.height,
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                Semantics(
                  button: true,
                  label: TrWords.coFPhotoAdd.tr(),
                  child: CustomPaint(
                    foregroundPainter: _DashedBorder(color: theme.line, radius: 12.r),
                    child: Material(
                      color: theme.cardColor,
                      borderRadius: 12.circular,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: state.uploading || state.sending ? null : () => _pick(context),
                        child: SizedBox.square(
                          dimension: 72.w,
                          child: Center(
                            child: state.uploading
                                ? AppLoader(size: 22.w)
                                : AppIcon(AppIcons.camera, size: 24.sp, color: theme.primary),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                for (final (i, a) in images.indexed)
                  SizedBox(
                    width: 72.w,
                    height: 72.w,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AuthImage(a.id, radius: 12.r),
                        // Above the picture, so the press effect is not hidden by it.
                        Material(
                          type: MaterialType.transparency,
                          borderRadius: 12.circular,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => PhotoViewer.show(context, count: images.length, initial: i, files: images),
                          ),
                        ),
                        Positioned(
                          top: 4.w,
                          right: 4.w,
                          child: Semantics(
                            button: true,
                            label: TrWords.coFPhotoDel.tr(),
                            child: Material(
                              color: const Color(0x8C000000),
                              shape: const CircleBorder(),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: state.sending ? null : () => bloc.add(TaskFormFileRemoved(a.id)),
                                child: SizedBox.square(
                                  dimension: 22.w,
                                  child: Center(
                                    child: AppIcon(AppIcons.x, size: 12.sp, color: const Color(0xFFFFFFFF)),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// A 1.5 px dashed rounded outline (Flutter has no dashed border of its own).
class _DashedBorder extends CustomPainter {
  /// Color of the dashes.
  final Color color;

  /// Corner radius of the outline.
  final double radius;

  /// Builds the painter.
  const _DashedBorder({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.75), Radius.circular(radius)));
    for (final metric in outline.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += 8) {
        canvas.drawPath(metric.extractPath(start, start + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color || old.radius != radius;
}
