part of 'bloc.dart';

/// Base of every action the profile edit form can dispatch.
sealed class ProfileEditEvent {
  /// Allows the events to have const constructors.
  const ProfileEditEvent();
}

/// The name was edited.
final class ProfileEditNameChanged extends ProfileEditEvent {
  /// New name text.
  final String value;

  /// Stores [value].
  const ProfileEditNameChanged(this.value);
}

/// The phone number was edited.
final class ProfileEditPhoneChanged extends ProfileEditEvent {
  /// New phone text, as typed (grouped by the input formatter).
  final String value;

  /// Stores [value].
  const ProfileEditPhoneChanged(this.value);
}

/// "Saqlash" was pressed.
final class ProfileEditSubmitted extends ProfileEditEvent {
  /// Validates and saves the name and phone.
  const ProfileEditSubmitted();
}
