part of 'bloc.dart';

/// Everything the dispatcher sheet renders itself from.
class DispatcherState extends Equatable {
  /// Request lifecycle: `loading` shows the skeleton, `success` the contacts (or the empty text), `error` the retry.
  final ScreenStatus status;

  /// Known contacts; while it is null the sheet requests them, once it is set no request is sent.
  final SupportContact? contact;

  /// Builds the initial state.
  const DispatcherState({this.status = ScreenStatus.initial, this.contact});

  @override
  List<Object?> get props => [status, contact?.phone, contact?.telegram, contact?.description];
}
