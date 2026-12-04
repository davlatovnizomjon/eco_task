part of 'bloc.dart';

/// Base of every action the people picker can dispatch.
sealed class PeopleEvent {
  /// Allows the events to have const constructors.
  const PeopleEvent();
}

/// The sheet opened or the search text changed.
final class PeopleSearched extends PeopleEvent {
  /// Search text; empty lists everyone.
  final String text;

  /// Carries the text.
  const PeopleSearched([this.text = '']);
}

/// A row was tapped.
final class PeopleToggled extends PeopleEvent {
  /// Id of the person.
  final String id;

  /// Carries the id.
  const PeopleToggled(this.id);
}
