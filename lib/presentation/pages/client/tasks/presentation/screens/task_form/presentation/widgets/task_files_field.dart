import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/file_attachment.dart';
import 'package:eco_task/presentation/public/dialogs/photo_viewer.dart';
import 'package:eco_task/presentation/public/dialogs/pick_source_sheet.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/auth_image.dart';

import '../../bloc/bloc.dart';

/// "Rasmlar" field of the order form: a dashed camera tile that adds photos (camera or gallery) followed by the
/// 72 px thumbnails of the photos already uploaded, each with a corner "x". Uploads happen at once; the form keeps the
/// ids.
class TaskFilesField extends StatelessWidget {
  /// Builds the field.
  const TaskFilesField({super.key});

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
            8.h.height,
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                Semantics(
                  button: true,
                  label: TrWords.coFPhotoAdd.tr(),
                  child: GestureDetector(
                    onTap: state.uploading || state.sending
                        ? null
                        : () async {
                            for (final f in await PickSourceSheet.show(context)) {
                              bloc.add(TaskFormFilePicked(f));
                            }
                          },
                    child: Container(
                      width: 72.w,
                      height: 72.w,
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: 12.circular,
                        border: Border.all(color: theme.line, width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child: state.uploading
                          ? SizedBox(
                              width: 22.w,
                              height: 22.w,
                              child: CircularProgressIndicator(strokeWidth: 2.w, color: theme.primary),
                            )
                          : AppIcon(AppIcons.camera, size: 24.sp, color: theme.primary),
                    ),
                  ),
                ),
                for (final (i, a) in images.indexed)
                  GestureDetector(
                    onTap: () => PhotoViewer.show(context, count: images.length, initial: i, files: images),
                    child: SizedBox(
                      width: 72.w,
                      height: 72.w,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AuthImage(a.id, radius: 12.r),
                          Positioned(
                            top: 4.w,
                            right: 4.w,
                            child: Semantics(
                              button: true,
                              label: TrWords.coFPhotoDel.tr(),
                              child: GestureDetector(
                                onTap: state.sending ? null : () => bloc.add(TaskFormFileRemoved(a.id)),
                                child: Container(
                                  width: 22.w,
                                  height: 22.w,
                                  decoration: const BoxDecoration(color: Color(0x8C000000), shape: BoxShape.circle),
                                  child: AppIcon(AppIcons.x, size: 12.sp, color: const Color(0xFFFFFFFF)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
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
