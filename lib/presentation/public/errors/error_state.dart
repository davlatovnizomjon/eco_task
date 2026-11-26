import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import '../widgets/app_icon.dart';
import 'bloc/bloc.dart';
import 'error_spec.dart';

/// Full-area state of a screen whose load failed. Every failure looks the same — a round tinted tile with a glyph, a
/// headline, a short hint and at most one button — and only the wording changes:
/// timeout, 404, 401, 403, 429, 500 or unknown. "No internet" is not one of them: it has its own dialog, and this widget
/// draws nothing for it. Pick the variant with [ErrorState.of] from the
/// `ScreenResponse` the failed request threw.
class ErrorState extends StatelessWidget {
  /// The failure to describe; null reads as an unknown error.
  final ScreenResponse? failure;

  /// Called by the retry button; without it the button is hidden (except "Qayta kirish", which goes to sign-in).
  final VoidCallback? onRetry;

  /// Builds the state.
  const ErrorState({super.key, this.failure, this.onRetry});

  /// Builds the state for [failure] with [onRetry] as its button action.
  factory ErrorState.of(ScreenResponse? failure, {VoidCallback? onRetry}) {
    return ErrorState(failure: failure, onRetry: onRetry);
  }

  @override
  Widget build(BuildContext context) {
    // "No internet" is not an error state: its dialog is on screen instead, over the empty page.
    if (isNoInternet(failure)) return const SizedBox.shrink();
    final spec = ErrorSpec.of(failure);
    // The bloc is created here and read through the builder's own context, which sits below the provider.
    return BlocProvider(
      create: (ctx) => SessionExpiredBloc(session: RepositoryProvider.of<SessionRepository>(ctx)),
      child: BlocConsumer<SessionExpiredBloc, SessionExpiredState>(
        listenWhen: (prev, cur) => cur.ended,
        listener: (context, state) => context.go(Routes.signIn.path),
        builder: (context, state) {
          final ending = state.ending;
          // "Qayta kirish" ends the session through its own bloc (and shows a spinner meanwhile); every other button is
          // the screen's retry.
          final action = spec.signIn
              ? () => context.read<SessionExpiredBloc>().add(const SessionEnded())
              : (spec.retry ? onRetry : null);

          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 88.w,
                    height: 88.w,
                    decoration: BoxDecoration(
                      color: spec.background(),
                      shape: BoxShape.circle,
                      // A soft shadow in the glyph's own color lifts the tile off the page.
                      boxShadow: [
                        BoxShadow(
                          color: spec.foreground().withValues(alpha: 0.22),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                          spreadRadius: -6,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(spec.icon, size: 40.sp, color: spec.foreground()),
                  ),
                  18.h.height,
                  Text(
                    spec.title.tr(),
                    textAlign: TextAlign.center,
                    style: theme.textStyle.copyWith(fontSize: 20.sp, height: 26 / 20, fontWeight: FontWeight.w700),
                  ),
                  6.h.height,
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 300.w),
                    child: Text(
                      spec.hint.tr(),
                      textAlign: TextAlign.center,
                      style: theme.cardSubtitle.copyWith(fontSize: 14.sp, height: 20 / 14, color: theme.grayText),
                    ),
                  ),
                  if (action != null) ...[
                    18.h.height,
                    // PrimaryButton: the press splash and the pointer hover tint come with it. IntrinsicWidth makes it hug its label.
                    IntrinsicWidth(
                      child: PrimaryButton(
                        text: spec.button.tr(),
                        icon: spec.buttonIcon,
                        height: 48.h,
                        padding: EdgeInsets.symmetric(horizontal: 28.w),
                        decoration: BoxDecoration(color: theme.primary, borderRadius: 14.circular),
                        textStyle: theme.textStyle.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: theme.onPrimary,
                        ),
                        isLoading: spec.signIn && ending,
                        showLabelWhileLoading: false,
                        onPressed: spec.signIn && ending ? null : action,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
