part of 'bloc.dart';

/// Base of every action the settings tab can dispatch.
sealed class SettingsEvent {
  /// Allows the events to have const constructors.
  const SettingsEvent();
}

/// The tab opened.
final class SettingsStarted extends SettingsEvent {
  /// Builds the event.
  const SettingsStarted();
}

/// The "Avtomatik qabul qilish" switch was flipped.
final class SettingsAutoChanged extends SettingsEvent {
  /// New position of the switch.
  final bool value;

  /// Builds the event.
  const SettingsAutoChanged(this.value);
}

/// A currency was picked from the "Valyuta" menu.
final class SettingsCurrencyChanged extends SettingsEvent {
  /// `USD` or `UZS`.
  final String value;

  /// Builds the event.
  const SettingsCurrencyChanged(this.value);
}
