import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/presentation/pages/admin/main/presentation/widgets/admin_bar.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

/// Header of the admin's home page: the menu button, the "Vazifalar" title, the notification bell with its unread badge and
/// the "new task" plus.
class AdminHomeHeader extends StatelessWidget {
  /// Builds the header.
  const AdminHomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminBar(
      title: TrWords.tasksTitle.tr(),
      leading: AdminBarAction(
        icon: AppIcons.menuLines,
        label: TrWords.coMenuA11y.tr(),
        onTap: () => Scaffold.of(context).openDrawer(),
      ),
      actions: [
        ValueListenableBuilder<int>(
          valueListenable: RepositoryProvider.of<NotificationsRepository>(context).unread,
          builder: (context, count, _) => AdminBarAction(
            icon: AppIcons.bellThin,
            label: TrWords.coMenuNotifs.tr(),
            badge: count,
            onTap: () => context.push(Routes.notifications.path),
          ),
        ),
        AdminBarAction(
          icon: AppIcons.plusThin,
          label: TrWords.admAddA11y.tr(),
          onTap: () => context.push(Routes.taskNew.path),
        ),
      ],
    );
  }
}
