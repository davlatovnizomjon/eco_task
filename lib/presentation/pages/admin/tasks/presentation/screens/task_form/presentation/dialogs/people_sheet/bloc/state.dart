part of 'bloc.dart';

/// What the people picker renders itself from.
class PeopleState extends Equatable {
  /// Lifecycle of the current search.
  final ScreenStatus status;

  /// One-shot feedback; reset by the next emit.
  final ScreenResponse? response;

  /// Current search text.
  final String search;

  /// People matching the search.
  final List<AppUser> people;

  /// Ids of the ticked people.
  final Set<String> selected;

  /// Builds the state.
  const PeopleState({
    this.status = ScreenStatus.initial,
    this.response,
    this.search = '',
    this.people = const [],
    this.selected = const {},
  });

  /// Copies the state; [response] resets unless passed.
  PeopleState copyWith({
    ScreenStatus? status,
    ScreenResponse? response,
    String? search,
    List<AppUser>? people,
    Set<String>? selected,
  }) => PeopleState(
    status: status ?? this.status,
    response: response,
    search: search ?? this.search,
    people: people ?? this.people,
    selected: selected ?? this.selected,
  );

  @override
  List<Object?> get props => [status, response, search, people, selected];
}
