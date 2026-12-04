import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/repository/chat_repository.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/presentation/pages/admin/dashboard/dashboard.dart';
import 'package:eco_task/presentation/pages/admin/profile/profile.dart';
import 'package:eco_task/presentation/pages/admin/reports/reports.dart';
import 'package:eco_task/presentation/pages/admin/settings/settings.dart';
import 'package:eco_task/presentation/pages/admin/tasks/tasks.dart';
import 'package:eco_task/presentation/public/widgets/floating_tab_bar.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/presentation/routes/home_tab.dart';

import '../bloc/bloc.dart';
import 'widgets/admin_drawer.dart';

/// Provides [MainBloc] (unread badge refresh). Signed-in UI of the admin role: five sections (home, tasks, chat,
/// reports, profile) kept alive under a floating bottom tab bar; every other screen is pushed from them.
class AdminShell extends StatelessWidget {
  /// Builds the admin shell.
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    final chatUnread = RepositoryProvider.of<ChatRepository>(context).unread;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (ctx) => MainBloc(
            repository: RepositoryProvider.of<NotificationsRepository>(ctx),
            chat: RepositoryProvider.of<ChatRepository>(ctx),
          )..add(const MainStarted()),
        ),
        // Signs out from the side menu.
        BlocProvider(create: (ctx) => ProfileBloc(session: RepositoryProvider.of<SessionRepository>(ctx))),
      ],
      child: ValueListenableBuilder<int>(
        valueListenable: homeTab,
        builder: (context, selected, _) {
          const sections = <Widget>[
            DashboardScreen(),
            TasksScreen(),
            // The chat tab opens the general room above the shell, so it has no section of its own.
            SizedBox.shrink(),
            ReportsScreen(),
            SettingsScreen(),
          ];
          final index = selected.clamp(0, sections.length - 1);
          return Scaffold(
            backgroundColor: theme.background,
            drawer: const AdminDrawer(),
            body: Stack(
              children: [
                Positioned.fill(
                  child: IndexedStack(index: index, children: sections),
                ),
                FloatingTabBar(
                  selected: index,
                  onSelected: (i) async {
                    if (i != 2) {
                      homeTab.value = i;
                      return;
                    }
                    final bloc = context.read<MainBloc>();
                    await context.push(Routes.chat.of('general'));
                    if (!bloc.isClosed) bloc.add(const MainStarted());
                  },
                  items: [
                    TabBarItem(icon: AppIcons.home, label: TrWords.navHome.tr()),
                    TabBarItem(icon: AppIcons.tasks, label: TrWords.tasksTitle.tr()),
                    TabBarItem(icon: AppIcons.msg, label: TrWords.admNavChat.tr(), badge: chatUnread, cta: true),
                    TabBarItem(icon: AppIcons.chart, label: TrWords.dashReportShort.tr()),
                    TabBarItem(icon: AppIcons.settings, label: TrWords.admNavSettings.tr()),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
