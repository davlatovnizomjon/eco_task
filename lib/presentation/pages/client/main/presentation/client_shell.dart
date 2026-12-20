import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/app_user.dart';
import 'package:eco_task/infrastructure/repository/notifications_repository.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/presentation/pages/client/profile/profile.dart';
import 'package:eco_task/presentation/pages/client/main/presentation/screens/main_orders/main_orders.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import '../bloc/bloc.dart';
import 'widgets/client_drawer.dart';
import 'widgets/main_header.dart';

/// Signed-in UI of the client: one home page (header with the "+" new order button and the active orders) with a left
/// menu. Provides [MainBloc] (unread badge, account refresh) and [ProfileBloc] (sign-out).
class ClientShell extends StatelessWidget {
  /// Builds the client shell.
  const ClientShell({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (ctx) => MainBloc(
            repository: RepositoryProvider.of<NotificationsRepository>(ctx),
            session: RepositoryProvider.of<SessionRepository>(ctx),
          )..add(const MainStarted()),
        ),
        BlocProvider(create: (ctx) => ProfileBloc(session: RepositoryProvider.of<SessionRepository>(ctx))),
      ],
      child: const _MainView(),
    );
  }
}

/// The home page: reads the account reactively, so a changed name or phone shows in the header and the menu at once.
class _MainView extends StatefulWidget {
  /// Builds the view.
  const _MainView();

  @override
  State<_MainView> createState() => _MainViewState();
}

/// Owns the reload counter that restarts the whole home page once the connection is back.
class _MainViewState extends State<_MainView> {
  /// Bumped to rebuild the order list from scratch (a new bloc, a new request).
  int _generation = 0;

  /// Reloads the whole home page: the unread counter and — through a new key — the order list. Called when the
  /// "Internet yo‘q" dialog confirms that the server is reachable again.
  void _reload() {
    context.read<MainBloc>().add(const MainStarted());
    setState(() => _generation++);
  }

  /// Opens the order form and reloads the page when it closes: an empty list has no pull-to-refresh, so this is how a
  /// new order appears.
  Future<void> _order() async {
    await context.push(Routes.taskNew.path);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final session = RepositoryProvider.of<SessionRepository>(context);
    return MultiBlocListener(
      listeners: [
        BlocListener<MainBloc, MainState>(
          listenWhen: (prev, cur) => cur.response != null,
          // The home page opens a dialog only for "no internet"; any other failure of this background request is silent.
          listener: (context, state) {
            if (isNoInternet(state.response)) showScreenResponse(context, state.response!, onRetry: _reload);
          },
        ),
        BlocListener<ProfileBloc, ProfileState>(
          listenWhen: (prev, cur) => cur.response != null,
          listener: (context, state) => showScreenResponse(context, state.response!),
        ),
      ],
      child: ValueListenableBuilder(
        valueListenable: session.user,
        builder: (context, auth, _) {
          // The session is cleared (sign-out, "Qayta kirish") a moment before the router leaves this page: keep the page background (not black) until then.
          if (auth == null) return ColoredBox(color: theme.background);
          final AppUser me = auth.user;
          return Scaffold(
            backgroundColor: theme.background,
            drawer: const ClientDrawer(),
            body: Column(
              children: [
                Builder(
                  builder: (context) =>
                      MainHeader(me: me, onMenu: () => Scaffold.of(context).openDrawer(), onOrder: _order),
                ),
                // A new key per reload builds a fresh order list (a new bloc, a new request).
                Expanded(
                  child: MainOrdersScreen(key: ValueKey(_generation), onRetry: _reload),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
