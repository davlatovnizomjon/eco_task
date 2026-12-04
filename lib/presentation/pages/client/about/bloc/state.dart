part of 'bloc.dart';

/// Sentinel that lets `copyWith` tell "leave this field alone" apart from "set it to null".
const _absent = Object();

/// Everything the "About us" screen renders itself from.
class AboutState extends Equatable {
  /// Request lifecycle of the page.
  final ScreenStatus status;

  /// One-shot feedback for the listener to present; reset by the next emit.
  final ScreenResponse? response;

  /// Why the last load failed (kept until the next failure); the error state describes it. Null before any failure.
  final ScreenResponse? failure;

  /// Page content (cached or fresh); null until the first answer.
  final AboutInfo? info;

  /// Builds the initial state.
  const AboutState({this.status = ScreenStatus.initial, this.response, this.failure, this.info});

  /// Copies the state, resetting [response] unless a new one is passed so it fires once.
  AboutState copyWith({ScreenStatus? status, Object? response = _absent, ScreenResponse? failure, AboutInfo? info}) =>
      AboutState(
        status: status ?? this.status,
        response: identical(response, _absent) ? null : response as ScreenResponse?,
        failure: failure ?? this.failure,
        info: info ?? this.info,
      );

  @override
  List<Object?> get props => [
    status,
    response,
    failure,
    info?.title,
    info?.paragraphs.join(),
    info?.imageUrl,
    info?.instagram,
  ];
}
