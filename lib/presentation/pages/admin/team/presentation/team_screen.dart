import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/user_role.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/team_repository.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/list_row.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/public/widgets/segmented_tabs.dart';
import 'package:eco_task/presentation/public/widgets/app_loader.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

import '../bloc/bloc.dart';

/// The admin's staff list (boards 5.2, 5.3): a bar with "+", two tabs (Xodimlar, Menejerlar) and one card of rows with
/// the avatar, the name and the specialty (a manager's phone); a tap opens the account to edit. Provides [TeamBloc] in
/// staff mode.
class TeamScreen extends StatelessWidget {
  /// Builds the screen.
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => TeamBloc(repository: RepositoryProvider.of<TeamRepository>(ctx))..add(const TeamStarted()),
      child: const _TeamView(),
    );
  }
}

/// Renders the bar, the tabs and the rows.
class _TeamView extends StatefulWidget {
  /// Builds the view.
  const _TeamView();

  @override
  State<_TeamView> createState() => _TeamViewState();
}

/// Owns the selected tab.
class _TeamViewState extends State<_TeamView> {
  /// Selected tab: 0 staff, 1 managers.
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TeamBloc, TeamState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<TeamBloc>();
        final people = [
          for (final u in state.items)
            if (u.role == (_tab == 0 ? UserRole.worker : UserRole.assistant)) u,
        ];
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(
                title: TrWords.csStaff.tr(),
                actions: [
                  HeaderAction(
                    icon: AppIcons.plus,
                    onTap: () =>
                        context.push('${Routes.memberForm.path}?client=0').then((_) => bloc.add(const TeamRefreshed())),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
                child: SegmentedTabs(
                  labels: [TrWords.csTabStaff.tr(), TrWords.csTabMgr.tr()],
                  selected: _tab,
                  onChanged: (i) => setState(() => _tab = i),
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
                          onRetry: () => bloc.add(const TeamStarted()),
                        ),
                        emptyPlaceholder: _tab == 0
                            ? EmptyView.tile(
                                icon: AppIcons.user,
                                title: TrWords.tmEStaffT.tr(),
                                message: TrWords.tmEStaffD.tr(),
                              )
                            : EmptyView.tile(
                                icon: AppIcons.shield,
                                title: TrWords.tmEMgrT.tr(),
                                message: TrWords.tmEMgrD.tr(),
                              ),
                        children: [
                          if (people.isNotEmpty)
                            CardWidget(
                              padding: EdgeInsets.zero,
                              decoration: theme.panelDecor,
                              child: Column(
                                children: [
                                  for (final (i, u) in people.indexed)
                                    ListRow(
                                      first: i == 0,
                                      dividerInset: 68,
                                      leading: UserAvatar(u.ref, size: 40.w),
                                      title: u.name,
                                      titleSize: 15,
                                      subtitle: _tab == 0 && u.specialty.isNotEmpty
                                          ? u.specialty
                                          : PhoneFormatter.display(u.phone),
                                      subtitleColor: theme.textSecondary,
                                      onTap: () => context
                                          .push('${Routes.memberForm.path}?client=0&edit=${u.id}')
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
