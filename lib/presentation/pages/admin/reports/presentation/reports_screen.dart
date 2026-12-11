import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/reports_repository.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/presentation/public/widgets/large_title_header.dart';

import '../overview/bloc/bloc.dart';
import 'dialogs/export_sheet/export_sheet.dart';
import 'widgets/income_card.dart';
import 'widgets/monthly_chart.dart';
import 'widgets/tasks_card.dart';

/// Admin report tab (boards 4.1–4.5): the title with a download action, the income card, the task split and the monthly
/// chart of finished tasks. Provides [OverviewBloc] over the app-wide [ReportsRepository].
class ReportsScreen extends StatelessWidget {
  /// Builds the tab.
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          OverviewBloc(repository: RepositoryProvider.of<ReportsRepository>(ctx))..add(const OverviewStarted()),
      child: const _ReportsView(),
    );
  }
}

/// Renders the header and the three cards.
class _ReportsView extends StatelessWidget {
  /// Builds the view.
  const _ReportsView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OverviewBloc, OverviewState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<OverviewBloc>();
        final overview = state.overview;
        final loading = overview == null && state.status != ScreenStatus.error;
        return Column(
          children: [
            LargeTitleHeader(
              title: TrWords.rptTitle.tr(),
              leading: HeaderAction(icon: AppIcons.left, onTap: () => context.pop()),
              actions: [
                Semantics(
                  button: true,
                  label: TrWords.rptExport.tr(),
                  child: Opacity(
                    opacity: loading ? 0.4 : 1,
                    child: HeaderAction(
                      icon: AppIcons.share,
                      onTap: () {
                        if (!loading) ExportSheet.show(context);
                      },
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: overview == null && state.status == ScreenStatus.error
                  ? EmptyView(
                      title: TrWords.cLoadFailed.tr(),
                      message: TrWords.cLoadFailedDesc.tr(),
                      icon: AppIcons.alert,
                      onRetry: () => bloc.add(const OverviewRefreshed()),
                    )
                  : Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h + MediaQuery.of(context).padding.bottom),
                      child: Column(
                        children: [
                          IncomeCard(
                            overview: overview,
                            currency: state.currency,
                            onToggle: () => bloc.add(const OverviewCurrencyToggled()),
                          ),
                          12.h.height,
                          TasksCard(
                            overview: overview,
                            currency: state.currency,
                            // The task list is the shell's home page, right under this screen.
                            onOpenTasks: () => context.pop(),
                          ),
                          12.h.height,
                          Expanded(
                            child: MonthlyChart(
                              overview: overview,
                              year: state.year,
                              onYear: (step) => bloc.add(OverviewYearMoved(step)),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
