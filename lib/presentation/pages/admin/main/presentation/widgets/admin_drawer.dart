import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/presentation/pages/admin/profile/profile.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/presentation/public/dialogs/confirm_dialog.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import 'drawer_header.dart';
import 'drawer_row.dart';
import 'language_popover.dart';

/// The admin's side menu (board 4.1): the account header (avatar, name, phone), "Hisobot", "Sozlamalar", "Profilni
/// tahrirlash", "Til" (opens the [LanguagePopover] under the row) and "Chiqish" pinned to the bottom. Signs out through the shell's
/// [ProfileBloc].
class AdminDrawer extends StatelessWidget {
  /// Builds the menu.
  const AdminDrawer({super.key});

  /// Asks to confirm, then signs out.
  void _signOut(BuildContext context) {
    /// Bloc of the shell, captured before the dialog's own route is pushed.
    final bloc = context.read<ProfileBloc>();
    ConfirmDialog.show(
      context,
      icon: AppIcons.logout,
      title: TrWords.coLogoutT.tr(),
      message: TrWords.coLogoutD.tr(),
      confirmText: TrWords.admLogout.tr(),
      onConfirm: () async {
        bloc.add(const ProfileSignedOut());
        // The shell is disposed once the router leaves for sign-in: wait for that, at most ten seconds.
        await bloc.stream
            .firstWhere((_) => false, orElse: () => bloc.state)
            .timeout(const Duration(seconds: 10), onTimeout: () => bloc.state);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = RepositoryProvider.of<SessionRepository>(context);
    return Drawer(
      width: 304.w,
      backgroundColor: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: 24.circularRadius)),
      child: ValueListenableBuilder(
        valueListenable: session.user,
        builder: (context, auth, _) {
          // The session is cleared a moment before the router leaves the page: nothing to draw then.
          final me = auth?.user;
          if (me == null) return const SizedBox.shrink();
          return Column(
            children: [
              AdminDrawerHeader(me: me),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
                child: Column(
                  children: [
                    DrawerRow(
                      icon: AppIcons.chart,
                      tone: StatusTone.info,
                      title: TrWords.dashReportShort.tr(),
                      onTap: () => context.push(Routes.reports.path),
                    ),
                    DrawerRow(
                      icon: AppIcons.settings,
                      tone: StatusTone.warn,
                      title: TrWords.admNavSettings.tr(),
                      onTap: () => context.push(Routes.settings.path),
                    ),
                    DrawerRow(
                      icon: AppIcons.edit,
                      title: TrWords.admEditProfile.tr(),
                      // The menu stays open behind the pushed screen.
                      onTap: () => context.push(Routes.profileEdit.path),
                    ),
                    // The row's own context anchors the language menu right under it.
                    Builder(
                      builder: (rowContext) => DrawerRow(
                        icon: AppIcons.globe,
                        tone: StatusTone.neutral,
                        title: TrWords.pfLang.tr(),
                        value: LanguagePopover.currentName(context),
                        onTap: () => LanguagePopover.show(rowContext),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(4.w, 8.h, 4.w, 32.h),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: theme.line)),
                ),
                child: DrawerRow(
                  icon: AppIcons.logout,
                  title: TrWords.admLogout.tr(),
                  danger: true,
                  onTap: () => _signOut(context),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
