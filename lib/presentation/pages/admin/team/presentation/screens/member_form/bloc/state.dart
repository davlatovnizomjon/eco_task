part of 'bloc.dart';

/// Everything the account form renders itself from.
class MemberFormState extends Equatable {
  /// Request lifecycle of the load, save or delete call.
  final ScreenStatus status;

  /// One-shot feedback for the listener to present; reset by the next emit.
  final ScreenResponse? response;

  /// First name text.
  final String first;

  /// Last name text.
  final String last;

  /// Raw (masked) phone text.
  final String phone;

  /// Chosen staff role (worker or manager).
  final UserRole role;

  /// Chosen specialty; empty when none.
  final String specialty;

  /// Address text (clients).
  final String address;

  /// The temporary password given to a new account.
  final String password;

  /// The account being edited, once loaded; null when opening a new one.
  final AppUser? seed;

  /// Flipped on the first submit attempt; until then no field turns red.
  final bool showErrors;

  /// One-shot: the saved account; the screen closes (a new account first shows its credentials).
  final AppUser? created;

  /// One-shot: the account was deleted; the screen closes.
  final bool deleted;

  /// Builds a state.
  const MemberFormState({
    required this.password,
    this.status = ScreenStatus.initial,
    this.response,
    this.first = '',
    this.last = '',
    this.phone = '',
    this.role = UserRole.worker,
    this.specialty = '',
    this.address = '',
    this.seed,
    this.showErrors = false,
    this.created,
    this.deleted = false,
  });

  /// Name error, independent of [showErrors].
  String? get firstError => first.trim().isEmpty ? TrWords.vNameRequired.tr() : null;

  /// Phone error, independent of [showErrors].
  String? get phoneError => phone.isEmpty
      ? TrWords.coPPhoneEmpty.tr()
      : PhoneFormatter.isValid(phone)
      ? null
      : TrWords.coPPhoneBad.tr();

  /// Name error the FIELD should display — nothing before the first submit.
  String? get visibleFirstError => showErrors ? firstError : null;

  /// Phone error the FIELD should display — nothing before the first submit.
  String? get visiblePhoneError => showErrors ? phoneError : null;

  /// Copy with the given fields replaced; [response], [created] and [deleted] clear unless passed again.
  MemberFormState copyWith({
    ScreenStatus? status,
    ScreenResponse? response,
    String? first,
    String? last,
    String? phone,
    UserRole? role,
    String? specialty,
    String? address,
    AppUser? seed,
    bool? showErrors,
    AppUser? created,
    bool deleted = false,
  }) => MemberFormState(
    status: status ?? this.status,
    response: response,
    first: first ?? this.first,
    last: last ?? this.last,
    phone: phone ?? this.phone,
    role: role ?? this.role,
    specialty: specialty ?? this.specialty,
    address: address ?? this.address,
    password: password,
    seed: seed ?? this.seed,
    showErrors: showErrors ?? this.showErrors,
    created: created,
    deleted: deleted,
  );

  @override
  List<Object?> get props => [
    status,
    response,
    first,
    last,
    phone,
    role,
    specialty,
    address,
    seed,
    showErrors,
    created,
    deleted,
  ];
}
