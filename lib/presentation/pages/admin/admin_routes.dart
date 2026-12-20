import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/stats_kind.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import 'announce/announce.dart';
import 'chat/chat.dart';
import 'company_text/company_text.dart';
import 'notifications/notifications.dart';
import 'profile/profile.dart';
import 'reports/reports.dart';
import 'settings/settings.dart';
import 'tasks/tasks.dart';
import 'team/team.dart';

/// Routes the admin UI serves; any other path is redirected home by the router.
const adminRoutes = <Routes>{
  Routes.chat,
  Routes.chatSearch,
  Routes.chatMedia,
  Routes.taskChat,
  Routes.clients,
  Routes.profileEdit,
  Routes.loginChange,
  Routes.taskNew,
  Routes.taskDetail,
  Routes.taskEdit,
  Routes.myTask,
  Routes.reports,
  Routes.settings,
  Routes.stats,
  Routes.team,
  Routes.memberForm,
  Routes.employee,
  Routes.employeeTasks,
  Routes.announce,
  Routes.companyText,
  Routes.notifications,
};

/// Builds the admin UI's screen for [route] ([s] carries its path and query parameters).
Widget adminScreen(Routes route, GoRouterState s) {
  return switch (route) {
    Routes.chatSearch => ChatSearchScreen(conversationId: s.pathParameters['id']!),
    Routes.chatMedia => ChatMediaScreen(conversationId: s.pathParameters['id']!),
    Routes.chat => ConversationScreen(conversationId: s.pathParameters['id']!),
    Routes.taskChat => ConversationScreen(taskId: s.pathParameters['id']!),
    Routes.clients => const ClientsScreen(),
    Routes.profileEdit => const ProfileEditScreen(),
    Routes.loginChange => const LoginChangeScreen(),
    Routes.taskNew => const TaskFormScreen(),
    Routes.taskDetail => TaskDetailScreen(taskId: s.pathParameters['id']!),
    Routes.taskEdit => TaskFormScreen(
      editId: s.pathParameters['id'],
      pickStaff: s.uri.queryParameters['pick'] == 'staff',
    ),
    // Both open from the side menu, above the shell, so each gets its own page background.
    Routes.reports => Scaffold(backgroundColor: theme.background, body: const ReportsScreen()),
    Routes.settings => Scaffold(backgroundColor: theme.background, body: const SettingsScreen()),
    Routes.stats => StatsScreen(kind: StatsKind.fromName(s.pathParameters['kind'])),
    Routes.myTask => TaskDetailScreen(taskId: s.pathParameters['id']!),
    Routes.team => const TeamScreen(),
    Routes.memberForm => MemberFormScreen(
      client: s.uri.queryParameters['client'] == '1',
      editId: s.uri.queryParameters['edit'],
    ),
    Routes.employee => EmployeeScreen(userId: s.pathParameters['id']!),
    Routes.employeeTasks => EmployeeTasksScreen(userId: s.pathParameters['id']!),
    Routes.announce => const AnnounceScreen(),
    Routes.companyText => CompanyTextScreen(kind: s.pathParameters['kind']!),
    Routes.notifications => const NotificationsScreen(),
    _ => throw StateError('The admin UI has no screen for $route'),
  };
}
