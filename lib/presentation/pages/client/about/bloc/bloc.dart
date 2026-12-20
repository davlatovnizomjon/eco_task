import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/about_info.dart';
import 'package:eco_task/infrastructure/repository/about_repository.dart';

part 'event.dart';
part 'state.dart';

/// Drives the "About us" screen: shows the copy fetched earlier at once, then replaces it with a fresh one.
class AboutBloc extends Bloc<AboutEvent, AboutState> {
  /// Source of the page; owned by the app root.
  final AboutRepository repository;

  /// Wires the handler of the screen.
  AboutBloc({required this.repository}) : super(const AboutState()) {
    on<AboutStarted>(_onStarted);
  }

  /// Loads the page; an error keeps a cached copy on screen.
  Future<void> _onStarted(AboutStarted event, Emitter<AboutState> emit) async {
    final cached = repository.cached;
    emit(state.copyWith(status: cached == null ? ScreenStatus.loading : ScreenStatus.success, info: cached));
    try {
      emit(state.copyWith(status: ScreenStatus.success, info: await repository.getAbout()));
    } catch (e) {
      final failed = e is ScreenResponse ? e : const UnExpectedErrorResponse();
      final fatal = state.info == null;
      emit(
        state.copyWith(
          status: fatal ? ScreenStatus.error : ScreenStatus.success,
          failure: failed,
          response: fatal && !isNoInternet(failed) ? null : failed,
        ),
      );
    }
  }
}
