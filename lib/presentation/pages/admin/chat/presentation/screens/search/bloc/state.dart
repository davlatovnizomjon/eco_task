part of 'bloc.dart';

/// What the search screen renders itself from.
class ChatSearchState extends Equatable {
  /// Lifecycle of the current search.
  final ScreenStatus status;

  /// One-shot failure.
  final ScreenResponse? response;

  /// Text searched for.
  final String text;

  /// Matching messages, newest first.
  final List<ChatMessage> results;

  /// Builds the state.
  const ChatSearchState({this.status = ScreenStatus.initial, this.response, this.text = '', this.results = const []});

  @override
  List<Object?> get props => [status, response, text, results];
}
