part of 'bloc.dart';

/// Base of every action the task form can dispatch.
sealed class TaskFormEvent {
  /// Allows the events to have const constructors.
  const TaskFormEvent();
}

/// The form opened — load the task when editing.
final class TaskFormStarted extends TaskFormEvent {
  /// Fires the initial load.
  const TaskFormStarted();
}

/// The user typed in the title field.
final class TaskFormTitleChanged extends TaskFormEvent {
  /// Raw field text.
  final String value;

  /// Carries the new title.
  const TaskFormTitleChanged(this.value);
}

/// The user typed in the description field.
final class TaskFormDescriptionChanged extends TaskFormEvent {
  /// Raw field text.
  final String value;

  /// Carries the new description.
  const TaskFormDescriptionChanged(this.value);
}

/// The user typed in the address field.
final class TaskFormAddressChanged extends TaskFormEvent {
  /// Raw field text.
  final String value;

  /// Carries the address.
  const TaskFormAddressChanged(this.value);
}

/// A day and time were picked in the date sheet.
final class TaskFormDueChanged extends TaskFormEvent {
  /// The chosen moment.
  final DateTime value;

  /// Carries the new date and time.
  const TaskFormDueChanged(this.value);
}

/// The user typed in the price field.
final class TaskFormRewardChanged extends TaskFormEvent {
  /// Raw (thousands-formatted) field text.
  final String value;

  /// Carries the new price text.
  const TaskFormRewardChanged(this.value);
}

/// The price currency changed.
final class TaskFormCurrencyChanged extends TaskFormEvent {
  /// `uzs` or `usd`.
  final String value;

  /// Carries the currency.
  const TaskFormCurrencyChanged(this.value);
}

/// A photo was picked and must be uploaded.
final class TaskFormFilePicked extends TaskFormEvent {
  /// The picked file.
  final PickedFile file;

  /// Carries the file.
  const TaskFormFilePicked(this.file);
}

/// A thumbnail's "x" was tapped.
final class TaskFormFileRemoved extends TaskFormEvent {
  /// Id of the file taken off the task.
  final int id;

  /// Carries the id.
  const TaskFormFileRemoved(this.id);
}

/// The user pressed send / save.
final class TaskFormSubmitted extends TaskFormEvent {
  /// Triggers validation and, if it passes, the save request.
  const TaskFormSubmitted();
}

/// A client was picked.
final class TaskFormClientChanged extends TaskFormEvent {
  /// Account id.
  final String id;

  /// Name shown on the task.
  final String name;

  /// Carries the client.
  const TaskFormClientChanged(this.id, this.name);
}

/// The employees of the task were picked.
final class TaskFormStaffChanged extends TaskFormEvent {
  /// The picked people.
  final List<UserRef> people;

  /// Carries the selection.
  const TaskFormStaffChanged(this.people);
}
