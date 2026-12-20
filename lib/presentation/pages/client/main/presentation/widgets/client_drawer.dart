import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/legal_kind.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/infrastructure/dto/models/app_user.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/presentation/pages/_auth/presentation/legal_page_launcher.dart';
import 'package:eco_task/presentation/pages/client/profile/profile.dart';
import 'package:eco_task/presentation/public/dialogs/confirm_dialog.dart';
import 'package:eco_task/presentation/public/dialogs/dispatcher_sheet/dispatcher_sheet.dart';
import 'package:eco_task/presentation/public/dialogs/language_sheet.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import 'drawer_header.dart';
import 'drawer_row.dart';

/// Left menu of the client: the account header (avatar, name, phone), then Profilni tahrirlash, Buyurtmalar tarixi, Bildirishnomalar (with the
/// unread counter), Dispetcher (its contacts sheet), Til (the language sheet), Maxfiylik siyosati and Biz haqimizda, and "Chiqish" pinned to the bottom. It does its own work: every
/// row pushes its screen (or opens the privacy page / the sign-out question) WITHOUT closing the menu, so the menu stays
/// open behind the pushed screen and is still there when the user comes back. It reads the account and the unread
/// counter itself and signs out through the shell's [ProfileBloc].
class ClientDrawer extends StatelessWidget {
  /// Builds the menu.
  const ClientDrawer({super.key});

  /// Asks to confirm, then signs out; the confirm button spins until the session is gone.
  void _signOut(BuildContext context) {
    /// Bloc of the shell, captured before the dialog's own route is pushed.
    final bloc = context.read<ProfileBloc>();
    ConfirmDialog.show(
      context,
      icon: AppIcons.logout,
      title: TrWords.coLogoutT.tr(),
      message: TrWords.coLogoutD.tr(),
      confirmText: TrWords.coMenuLogout.tr(),
      onConfirm: () async {
        bloc.add(const ProfileSignedOut());
        // The shell (and its bloc) is disposed once the router leaves for sign-in: wait for that, at most ten seconds.
        await bloc.stream
            .firstWhere((_) => false, orElse: () => bloc.state)
            .timeout(const Duration(seconds: 10), onTimeout: () => bloc.state);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = RepositoryProvider.of<SessionRepository>(context);
    final unread = RepositoryProvider.of<NotificationsRepository>(context).unread;
    // The session is cleared a moment before the router leaves the page: nothing to draw then.
    return ValueListenableBuilder(
      valueListenable: session.user,
      builder: (context, auth, _) {
        final me = auth?.user;
        if (me == null) return const SizedBox.shrink();
        return _drawer(context, me, unread);
      },
    );
  }

  /// The menu for the signed-in client [me].
  Widget _drawer(BuildContext context, AppUser me, ValueListenable<int> unread) {
    return Drawer(
      width: 304.w,
      backgroundColor: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: 24.circularRadius)),
      child: Column(
        children: [
          ClientDrawerHeader(me: me),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
            child: Column(
              children: [
                DrawerRow(
                  icon: AppIcons.edit,
                  title: TrWords.coMenuProfile.tr(),
                  onTap: () => context.push(Routes.profileEdit.path),
                ),
                DrawerRow(
                  icon: AppIcons.tasks,
                  title: TrWords.coMenuArchive.tr(),
                  onTap: () => context.push(Routes.archive.path),
                ),
                ValueListenableBuilder<int>(
                  valueListenable: unread,
                  builder: (context, count, _) => DrawerRow(
                    icon: AppIcons.bell,
                    tone: StatusTone.info,
                    title: TrWords.coMenuNotifs.tr(),
                    badge: count,
                    onTap: () => context.push(Routes.notifications.path),
                  ),
                ),
                DrawerRow(
                  icon: AppIcons.headset,
                  tone: StatusTone.info,
                  title: TrWords.coDispTitle.tr(),
                  onTap: () => DispatcherSheet.show(context),
                ),
                DrawerRow(
                  icon: AppIcons.globe,
                  tone: StatusTone.info,
                  title: TrWords.pfLang.tr(),
                  value: LanguageSheet.currentName(context),
                  onTap: () => LanguageSheet.show(context),
                ),
                DrawerRow(
                  icon: AppIcons.shield,
                  tone: StatusTone.neutral,
                  title: TrWords.coMenuPrivacy.tr(),
                  onTap: () => openLegalPage(context, LegalKind.privacy),
                ),
                DrawerRow(
                  icon: AppIcons.info,
                  title: TrWords.coMenuAbout.tr(),
                  onTap: () => context.push(Routes.about.path),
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
              title: TrWords.coMenuLogout.tr(),
              danger: true,
              onTap: () => _signOut(context),
            ),
          ),
        ],
      ),
    );
  }
}
