import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/response_helper.dart';

/// Color family of an [ErrorState] tile.
enum ErrorTone {
  /// Amber: connection problems and waiting.
  warn,

  /// Red: the server failed.
  error,

  /// Blue: the session ended.
  info,

  /// Gray: nothing found, no permission, unknown.
  neutral,
}

/// One variant of the [ErrorState] (see `error_state.dart`): its wording, glyph, colors and button.
class ErrorSpec {
  /// Glyph of the tile.
  final String icon;

  /// Translation key of the headline.
  final String title;

  /// Translation key of the hint.
  final String hint;

  /// Color family of the tile.
  final ErrorTone tone;

  /// False for variants that have no retry button (no permission, too many requests).
  final bool retry;

  /// True when the button leads to the sign-in screen instead of retrying.
  final bool signIn;

  /// Translation key of the button label.
  final String button;

  /// Glyph of the button.
  final String buttonIcon;

  /// Builds a variant.
  const ErrorSpec({
    required this.icon,
    required this.title,
    required this.hint,
    required this.tone,
    this.retry = true,
    this.signIn = false,
    this.button = TrWords.cRetry,
    this.buttonIcon = AppIcons.refresh,
  });

  /// The variant that describes [failure]: wording, glyph, colors and button.
  factory ErrorSpec.of(ScreenResponse? failure) => switch (failure) {
    ConnectionErrorResponse(timedOut: true) => ErrorSpec(
      icon: AppIcons.clock,
      title: TrWords.errTimeT,
      hint: TrWords.errTimeD,
      tone: ErrorTone.warn,
    ),
    ServerErrorResponse() => ErrorSpec(
      icon: AppIcons.alert,
      title: TrWords.errSrvT,
      hint: TrWords.errSrvD,
      tone: ErrorTone.error,
    ),
    ForbiddenResponse() => ErrorSpec(
      icon: AppIcons.lock,
      title: TrWords.errForbT,
      hint: TrWords.errForbD,
      tone: ErrorTone.neutral,
      retry: false,
    ),
    UnAuthorizedResponse() => ErrorSpec(
      icon: AppIcons.key,
      title: TrWords.errSessT,
      hint: TrWords.errSessD,
      tone: ErrorTone.info,
      button: TrWords.errSessBtn,
      buttonIcon: AppIcons.logout,
      signIn: true,
    ),
    MessageErrorResponse(statusCode: 404) => ErrorSpec(
      icon: AppIcons.search,
      title: TrWords.errNfT,
      hint: TrWords.errNfD,
      tone: ErrorTone.neutral,
      button: TrWords.cRefresh,
    ),
    MessageErrorResponse(statusCode: 429) => ErrorSpec(
      icon: AppIcons.alarm,
      title: TrWords.errRateT,
      hint: TrWords.errRateD,
      tone: ErrorTone.warn,
      retry: false,
    ),
    _ => ErrorSpec(icon: AppIcons.alert, title: TrWords.errUnkT, hint: TrWords.errUnkD, tone: ErrorTone.neutral),
  };

  /// Tile fill.
  Color background() => switch (tone) {
    ErrorTone.warn => theme.warnBg,
    ErrorTone.error => theme.redBg,
    ErrorTone.info => theme.infoBg,
    ErrorTone.neutral => theme.cardColorLight,
  };

  /// Glyph color.
  Color foreground() => switch (tone) {
    ErrorTone.warn => theme.warn,
    ErrorTone.error => theme.red,
    ErrorTone.info => theme.info,
    ErrorTone.neutral => theme.textSecondary,
  };
}
