import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/infrastructure/repository/support_repository.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

import 'bloc/bloc.dart';

/// "Internet aloqasi yo‘q" dialog body, shown through the app's `showCenterDialog` like every other dialog: an amber tile
/// with the no-wifi glyph, the headline, a short hint and one green "Qayta urinish" button. The dialog cannot be dismissed
/// (no tap outside, no back button): only "Qayta urinish" leaves it, and only when a real request shows the server is
/// reachable again — then the dialog closes and [onRetry] reloads the screen. While the check runs the button shows only
/// the platform spinner; while the server is still unreachable the dialog stays and says so. Only one such dialog is open
/// at a time, however many requests fail together. Provides [NoInternetBloc]; open it with [NoInternetDialog.show].
class NoInternetDialog extends StatelessWidget {
  /// Reloads the screen that failed; runs after the dialog closed because the connection is back.
  final VoidCallback? onRetry;

  /// Builds the dialog body.
  const NoInternetDialog({super.key, this.onRetry});

  /// True while a dialog is on screen, so a burst of failed requests does not stack several of them.
  static bool _open = false;

  /// Shows the dialog over [context]; does nothing when one is already open.
  static Future<void> show(BuildContext context, {VoidCallback? onRetry}) async {
    if (_open) return;
    _open = true;
    try {
      await showCenterDialog<void>(NoInternetDialog(onRetry: onRetry), context, isCancelable: false);
    } finally {
      _open = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => NoInternetBloc(repository: RepositoryProvider.of<SupportRepository>(ctx)),
      // The back button must not close it either.
      child: PopScope(canPop: false, child: _Body(onRetry: onRetry)),
    );
  }
}

/// Renders the content and reacts to the connection coming back.
class _Body extends StatelessWidget {
  /// Reloads the failed screen once the dialog closed.
  final VoidCallback? onRetry;

  /// Builds the content.
  const _Body({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoInternetBloc, NoInternetState>(
      listenWhen: (prev, cur) => cur.online,
      listener: (context, state) {
        Navigator.of(context, rootNavigator: true).pop();
        onRetry?.call();
      },
      builder: (context, state) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon.tile(AppIcons.wifioff, tone: StatusTone.warn, size: 56),
          14.h.height,
          Text(TrWords.errNetT.tr(), textAlign: TextAlign.center, style: theme.cardTitle),
          6.h.height,
          Text(
            (state.stillOffline ? TrWords.errStillOffline : TrWords.errNetD).tr(),
            textAlign: TextAlign.center,
            style: theme.cardSubtitle.copyWith(height: 1.4),
          ),
          20.h.height,
          PrimaryButton(
            text: TrWords.cRetry.tr(),
            icon: AppIcons.refresh,
            height: 46.h,
            isLoading: state.checking,
            showLabelWhileLoading: false,
            onPressed: () => context.read<NoInternetBloc>().add(const NoInternetRetried()),
          ),
        ],
      ),
    );
  }
}
