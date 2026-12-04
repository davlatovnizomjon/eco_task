part of 'bloc.dart';

/// What the text editor shows.
class CompanyTextState extends Equatable {
  /// Request lifecycle (loading the text, then saving it).
  final ScreenStatus status;

  /// True once the published text arrived: the fields are filled from it only then.
  final bool loaded;

  /// Headline (About only).
  final String title;

  /// The text.
  final String message;

  /// Instagram link (About only).
  final String instagram;

  /// One-shot: the text was published.
  final bool saved;

  /// A failure to show once.
  final ScreenResponse? response;

  /// Builds a state.
  const CompanyTextState({
    this.status = ScreenStatus.initial,
    this.loaded = false,
    this.title = '',
    this.message = '',
    this.instagram = '',
    this.saved = false,
    this.response,
  });

  /// Copy with the given fields replaced; [response] and [saved] are cleared unless given again.
  CompanyTextState copyWith({
    ScreenStatus? status,
    String? title,
    String? message,
    String? instagram,
    bool saved = false,
    ScreenResponse? response,
  }) => CompanyTextState(
    status: status ?? this.status,
    loaded: loaded,
    title: title ?? this.title,
    message: message ?? this.message,
    instagram: instagram ?? this.instagram,
    saved: saved,
    response: response,
  );

  @override
  List<Object?> get props => [status, loaded, title, message, instagram, saved, response];
}
