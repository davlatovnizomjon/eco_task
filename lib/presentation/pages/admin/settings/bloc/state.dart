part of 'bloc.dart';

/// What the settings tab shows.
class SettingsState extends Equatable {
  /// The company's switches; null until the first answer (the defaults show meanwhile).
  final CompanySettings? settings;

  /// A failure to show once.
  final ScreenResponse? response;

  /// Builds a state.
  const SettingsState({this.settings, this.response});

  @override
  List<Object?> get props => [settings?.autoAccept, settings?.currency, response];
}
