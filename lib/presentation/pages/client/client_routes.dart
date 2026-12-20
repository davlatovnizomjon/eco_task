import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/presentation/routes/entity/routes.dart';

import 'about/about.dart';
import 'archive/archive.dart';
import 'chat/chat.dart';
import 'notifications/notifications.dart';
import 'profile/profile.dart';
import 'tasks/tasks.dart';

/// Routes the client UI serves; any other path is redirected home by the router.
const clientRoutes = <Routes>{
  Routes.taskNew,
  Routes.taskDetail,
  Routes.taskEdit,
  Routes.taskChat,
  Routes.archive,
  Routes.notifications,
  Routes.profileEdit,
  Routes.about,
};

/// Client pages that rise from the bottom edge instead of sliding in from the side.
const clientRisingRoutes = <Routes>{Routes.taskNew};

/// Builds the client UI's screen for [route] ([s] carries its path and query parameters). Orders are the app's
/// tasks, so the order details, the order form and the order chat are the task screens.
Widget clientScreen(Routes route, GoRouterState s) {
  return switch (route) {
    Routes.taskNew => const TaskFormScreen(),
    Routes.taskDetail => TaskDetailScreen(taskId: s.pathParameters['id']!),
    Routes.taskEdit => TaskFormScreen(editId: s.pathParameters['id']),
    Routes.taskChat => ConversationScreen(taskId: s.pathParameters['id']!),
    Routes.archive => const ArchiveScreen(),
    Routes.notifications => const NotificationsScreen(),
    Routes.profileEdit => const ProfileEditScreen(),
    Routes.about => const AboutScreen(),
    _ => throw StateError('The client UI has no screen for $route'),
  };
}
