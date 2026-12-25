import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/reports_repository.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/app_loader.dart';

import 'bloc/bloc.dart';

/// "Hisobotni yuklab olish" sheet (board 4.3): a title with a close X, a note, four rows (staff, clients, income and
/// expenses, tasks) and "Hammasini yuklab olish". A row downloads its Excel file and opens the share sheet so the file
/// can be saved or sent; the row spins meanwhile.
class ExportSheet extends StatelessWidget {
  /// Builds the sheet; use [show].
  const ExportSheet({super.key});

  /// Opens the sheet.
  static Future<void> show(BuildContext context) {
    final repository = RepositoryProvider.of<ReportsRepository>(context);
    return showBottomDialog<void>(
      BlocProvider(
        create: (_) => ExportBloc(repository: repository),
        child: const ExportSheet(),
      ),
      context,
    );
  }

  /// Hands [file] to the phone's share sheet (save to files, send, open in another app).
  Future<void> _share(ExportFile file) async {
    if (kIsWeb) {
      // A browser has no temporary files: the bytes are handed over directly (shared, or downloaded).
      final data = XFile.fromData(Uint8List.fromList(file.bytes), name: file.name);
      await SharePlus.instance.share(ShareParams(files: [data], fileNameOverrides: [file.name]));
      return;
    }
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/${file.name}';
    await File(path).writeAsBytes(file.bytes, flush: true);
    await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
  }

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('staff', AppIcons.users, StatusTone.info, TrWords.rptExStaff.tr(), TrWords.rptExStaffD.tr()),
      ('clients', AppIcons.user, StatusTone.warn, TrWords.rptExClients.tr(), TrWords.rptExClientsD.tr()),
      ('finance', AppIcons.wallet, StatusTone.primary, TrWords.rptExFin.tr(), TrWords.rptExFinD.tr()),
      ('tasks', AppIcons.tasks, StatusTone.neutral, TrWords.rptExTasks.tr(), TrWords.rptExTasksD.tr()),
    ];
    return BlocConsumer<ExportBloc, ExportState>(
      listenWhen: (prev, cur) => cur.file != null || cur.response != null,
      listener: (context, state) async {
        if (state.response != null) showScreenResponse(context, state.response!);
        if (state.file != null) await _share(state.file!);
      },
      builder: (context, state) {
        final bloc = context.read<ExportBloc>();
        final idle = state.busy == null;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    TrWords.rptExportTitle.tr(),
                    style: theme.textStyle.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700),
                  ),
                ),
                Semantics(
                  button: true,
                  label: TrWords.rptSheetClose.tr(),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      customBorder: const CircleBorder(),
                      child: SizedBox.square(
                        dimension: 40.w,
                        child: Center(
                          child: AppIcon(AppIcons.x, size: 22.sp, color: theme.textSecondary),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            4.h.height,
            Text(
              TrWords.rptExportNote.tr(),
              style: theme.cardSubtitle.copyWith(fontSize: 13.sp, height: 18 / 13),
            ),
            12.h.height,
            Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: 16.circular,
                border: Border.all(color: theme.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, (kind, icon, tone, title, hint)) in rows.indexed)
                    InkWell(
                      onTap: idle ? () => bloc.add(ExportRequested(kind)) : null,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          border: i == 0 ? null : Border(top: BorderSide(color: theme.line, width: 0.5)),
                        ),
                        child: Row(
                          children: [
                            AppIcon.tile(icon, tone: tone, size: 40),
                            12.w.width,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: theme.textStyle.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w600),
                                  ),
                                  2.h.height,
                                  Text(hint, style: theme.cardSubtitle.copyWith(fontSize: 13.sp)),
                                ],
                              ),
                            ),
                            Container(
                              width: 36.w,
                              height: 36.w,
                              decoration: BoxDecoration(color: theme.primaryTint, borderRadius: 10.circular),
                              alignment: Alignment.center,
                              child: state.busy == kind
                                  ? AppLoader(size: 18.w)
                                  : Transform.rotate(
                                      angle: 3.14159265,
                                      child: AppIcon(AppIcons.upload, size: 18.sp, color: theme.primary),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            16.h.height,
            PrimaryButton.unActive(
              text: TrWords.rptExAll.tr(),
              icon: AppIcons.upload,
              height: 52.h,
              onPressed: idle ? () => bloc.add(const ExportRequested('all')) : null,
            ),
            8.h.height,
          ],
        );
      },
    );
  }
}
