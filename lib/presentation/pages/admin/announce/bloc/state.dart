part of 'bloc.dart';

/// What the announcement form shows.
class AnnounceState extends Equatable {
  /// Who gets it: `all`, `workers`, `managers` or `clients`.
  final String audience;

  /// Title text.
  final String title;

  /// Body text.
  final String body;

  /// Request lifecycle of the send.
  final ScreenStatus status;

  /// How many people got it, once sent; null before.
  final int? recipients;

  /// A failure to show once.
  final ScreenResponse? response;

  /// Builds a state.
  const AnnounceState({
    this.audience = 'all',
    this.title = '',
    this.body = '',
    this.status = ScreenStatus.initial,
    this.recipients,
    this.response,
  });

  /// True when both the title and the text hold something: only then the button is active.
  bool get canSend => title.trim().isNotEmpty && body.trim().isNotEmpty;

  /// Copy with the given fields replaced; [response] is cleared unless given again.
  AnnounceState copyWith({
    String? audience,
    String? title,
    String? body,
    ScreenStatus? status,
    int? recipients,
    ScreenResponse? response,
  }) => AnnounceState(
    audience: audience ?? this.audience,
    title: title ?? this.title,
    body: body ?? this.body,
    status: status ?? this.status,
    recipients: recipients ?? this.recipients,
    response: response,
  );

  @override
  List<Object?> get props => [audience, title, body, status, recipients, response];
}
