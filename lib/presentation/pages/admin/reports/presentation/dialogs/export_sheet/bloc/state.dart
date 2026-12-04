part of 'bloc.dart';

/// A downloaded file: its name and content.
typedef ExportFile = ({String name, List<int> bytes});

/// What the download sheet shows.
class ExportState extends Equatable {
  /// Kind being downloaded now (its row spins); null when idle.
  final String? busy;

  /// The file that just arrived, to be shared once.
  final ExportFile? file;

  /// A failure to show once.
  final ScreenResponse? response;

  /// Builds a state.
  const ExportState({this.busy, this.file, this.response});

  @override
  List<Object?> get props => [busy, file?.name, file?.bytes.length, response];
}
