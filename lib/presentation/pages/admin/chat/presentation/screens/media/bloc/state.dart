part of 'bloc.dart';

/// What the media screen renders itself from.
class ChatMediaState extends Equatable {
  /// Lifecycle of the load.
  final ScreenStatus status;

  /// One-shot failure.
  final ScreenResponse? response;

  /// Every file of the room, newest first.
  final List<FileAttachment> items;

  /// True while the files tab is shown.
  final bool showFiles;

  /// Builds the state.
  const ChatMediaState({
    this.status = ScreenStatus.initial,
    this.response,
    this.items = const [],
    this.showFiles = false,
  });

  /// Copies the state; [response] resets unless passed.
  ChatMediaState copyWith({
    ScreenStatus? status,
    ScreenResponse? response,
    List<FileAttachment>? items,
    bool? showFiles,
  }) => ChatMediaState(
    status: status ?? this.status,
    response: response,
    items: items ?? this.items,
    showFiles: showFiles ?? this.showFiles,
  );

  @override
  List<Object?> get props => [status, response, items, showFiles];
}
