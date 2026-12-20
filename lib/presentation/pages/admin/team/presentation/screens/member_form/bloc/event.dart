part of 'bloc.dart';

/// Base of every action the account form can dispatch.
sealed class MemberFormEvent {
  /// Allows the events to have const constructors.
  const MemberFormEvent();
}

/// A text field changed.
final class MemberFormChanged extends MemberFormEvent {
  /// New first name, or null to keep it.
  final String? first;

  /// New last name, or null to keep it.
  final String? last;

  /// New (masked) phone text, or null to keep it.
  final String? phone;

  /// New address text, or null to keep it.
  final String? address;

  /// Builds the event.
  const MemberFormChanged({this.first, this.last, this.phone, this.address});
}

/// The "Lavozim" segment changed (staff form).
final class MemberFormRoleChanged extends MemberFormEvent {
  /// Chosen role: worker or manager.
  final UserRole value;

  /// Builds the event.
  const MemberFormRoleChanged(this.value);
}

/// A specialty was picked in its sheet (staff form).
final class MemberFormSpecialtyChanged extends MemberFormEvent {
  /// The chosen specialty.
  final String value;

  /// Builds the event.
  const MemberFormSpecialtyChanged(this.value);
}

/// The edit form opened: load the account.
final class MemberFormStarted extends MemberFormEvent {
  /// Builds the event.
  const MemberFormStarted();
}

/// "Saqlash" / "Qo‘shish" was pressed.
final class MemberFormSubmitted extends MemberFormEvent {
  /// Builds the event.
  const MemberFormSubmitted();
}

/// The delete dialog was confirmed.
final class MemberFormDeleted extends MemberFormEvent {
  /// Builds the event.
  const MemberFormDeleted();
}
