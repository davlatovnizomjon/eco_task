import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/report_overview.dart';
import 'package:eco_task/infrastructure/repository/reports_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives the report tab: loads the numbers of the chosen currency and year cache-first; switching the currency or the
/// year loads again.
class OverviewBloc extends Bloc<OverviewEvent, OverviewState> {
  /// Data source of the numbers; owned by the app root.
  final ReportsRepository repository;

  /// Wires the handlers.
  OverviewBloc({required this.repository}) : super(OverviewState(year: DateTime.now().year)) {
    on<OverviewStarted>((event, emit) => _load(emit));
    on<OverviewRefreshed>((event, emit) => _load(emit));
    on<OverviewCurrencyToggled>((event, emit) {
      emit(state.copyWith(currency: state.currency == 'USD' ? 'UZS' : 'USD'));
      return _load(emit);
    });
    on<OverviewYearMoved>((event, emit) {
      emit(state.copyWith(year: state.year + event.step));
      return _load(emit);
    });
  }

  /// Shows the cached answer of the chosen currency and year at once (a shimmer without one), then the fresh one. A
  /// failure keeps whatever is on screen; an answer for a choice that is no longer current is dropped.
  Future<void> _load(Emitter<OverviewState> emit) async {
    final (currency, year) = (state.currency, state.year);
    final cached = repository.cachedOverview(currency, year);
    emit(state.copyWith(overview: cached, clearOverview: cached == null, status: ScreenStatus.loading));
    try {
      final fresh = await repository.getOverview(currency, year);
      if (state.currency != currency || state.year != year) return;
      emit(state.copyWith(overview: fresh, status: ScreenStatus.success));
    } catch (e) {
      if (state.currency != currency || state.year != year) return;
      emit(
        state.copyWith(
          status: state.overview == null ? ScreenStatus.error : ScreenStatus.success,
          response: e is ScreenResponse ? e : const UnExpectedErrorResponse(),
        ),
      );
    }
  }
}
