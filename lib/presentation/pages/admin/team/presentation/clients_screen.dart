import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/team_repository.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/list_row.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/public/widgets/search_field.dart';
import 'package:eco_task/presentation/public/widgets/app_loader.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

import '../bloc/bloc.dart';

/// Pushed clients list of the admin: search, an all / with-requests / without-requests switch and one row per
/// The admin's client list (board 5.13): a bar with "+", a search field and one card of rows (avatar, name, phone); a
/// tap opens the account to edit. Provides [TeamBloc] in client mode.
class ClientsScreen extends StatelessWidget {
  /// Builds the screen.
  const ClientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          TeamBloc(repository: RepositoryProvider.of<TeamRepository>(ctx))..add(const TeamTabChanged(clients: true)),
      child: const _ClientsView(),
    );
  }
}

/// Renders the bar, the search field and the rows.
class _ClientsView extends StatefulWidget {
  /// Builds the view.
  const _ClientsView();

  @override
  State<_ClientsView> createState() => _ClientsViewState();
}

/// Owns the search debounce.
class _ClientsViewState extends State<_ClientsView> {
  /// Delays the search request until typing pauses.
  Timer? _debounce;

  /// Search text controller.
  final _search = TextEditingController();

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TeamBloc, TeamState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<TeamBloc>();
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(
                title: TrWords.csClients.tr(),
                actions: [
                  HeaderAction(
                    icon: AppIcons.plus,
                    onTap: () =>
                        context.push('${Routes.memberForm.path}?client=1').then((_) => bloc.add(const TeamRefreshed())),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
                child: SearchField(
                  hint: TrWords.tmSearch.tr(),
                  controller: _search,
                  onChanged: (v) {
                    _debounce?.cancel();
                    _debounce = Timer(const Duration(milliseconds: 400), () => bloc.add(TeamSearchChanged(v)));
                  },
                ),
              ),
              Expanded(
                child: state.items.isEmpty && state.status.isLoading
                    ? const Center(child: AppLoader())
                    : RefreshList(
                        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h + ScreenSize.bottomInset(context)),
                        gap: 0,
                        onRefresh: () async {
                          bloc.add(const TeamRefreshed());
                          await bloc.stream.firstWhere((s) => !s.refreshing);
                        },
                        onLoadMore: () => bloc.add(const TeamMoreRequested()),
                        isLoadingMore: state.isLoadingMore,
                        isError: state.status.isError,
                        errorPlaceholder: EmptyView(
                          title: TrWords.cLoadFailed.tr(),
                          message: TrWords.cLoadFailedDesc.tr(),
                          icon: AppIcons.alert,
                          onRetry: () => bloc.add(const TeamTabChanged(clients: true)),
                        ),
                        emptyPlaceholder: EmptyView.tile(
                          icon: AppIcons.users,
                          title: TrWords.tmEClAllT.tr(),
                          message: TrWords.tmEClAllD.tr(),
                        ),
                        children: [
                          if (state.items.isNotEmpty)
                            CardWidget(
                              padding: EdgeInsets.zero,
                              decoration: theme.panelDecor,
                              child: Column(
                                children: [
                                  for (final (i, u) in state.items.indexed)
                                    ListRow(
                                      first: i == 0,
                                      dividerInset: 68,
                                      leading: UserAvatar(u.ref, size: 40.w),
                                      title: u.name,
                                      titleSize: 15,
                                      subtitle: PhoneFormatter.display(u.phone),
                                      subtitleColor: theme.textSecondary,
                                      onTap: () => context
                                          .push('${Routes.memberForm.path}?client=1&edit=${u.id}')
                                          .then((_) => bloc.add(const TeamRefreshed())),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
