import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/repository/chat_repository.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/presentation/pages/admin/profile/profile.dart';
import 'package:eco_task/presentation/pages/admin/tasks/tasks.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import '../bloc/bloc.dart';
import 'widgets/admin_drawer.dart';
import 'widgets/chat_fab.dart';

/// Provides [MainBloc] (unread badge refresh). Signed-in UI of the admin role: ONE home page, the task list, with the
/// side menu ([AdminDrawer]) and the round general-chat button; there is no tab bar, every other screen is pushed.
class AdminShell extends StatelessWidget {
  /// Builds the admin shell.
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    final chatUnread = RepositoryProvider.of<ChatRepository>(context).unread;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          // Created at once: nothing reads the bloc while building, and the bell's badge needs its first load.
          lazy: false,
          create: (ctx) => MainBloc(
            repository: RepositoryProvider.of<NotificationsRepository>(ctx),
            chat: RepositoryProvider.of<ChatRepository>(ctx),
          )..add(const MainStarted()),
        ),
        // Signs out from the side menu.
        BlocProvider(create: (ctx) => ProfileBloc(session: RepositoryProvider.of<SessionRepository>(ctx))),
      ],
      child: Scaffold(
        backgroundColor: theme.background,
        drawer: const AdminDrawer(),
        body: Stack(
          children: [
            // The task list is the whole home page: reports, settings and everything else open from the menu.
            const Positioned.fill(child: TasksScreen()),
            Positioned(
              right: 20.w,
              bottom: 16.h + MediaQuery.of(context).padding.bottom.clamp(14.h, 60.h),
              child: Builder(
                builder: (context) => ChatFab(
                  unread: chatUnread,
                  onTap: () async {
                    final bloc = context.read<MainBloc>();
                    await context.push(Routes.chat.of('general'));
                    if (!bloc.isClosed) bloc.add(const MainStarted());
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
