part of 'bloc.dart';

/// Sentinel that lets `copyWith` tell "leave this field alone" apart from "set it to null".
const _absent = Object();

/// Everything the profile edit form renders itself from.
class ProfileEditState extends Equatable {
  /// Request lifecycle of the save.
  final ScreenStatus status;

  /// One-shot feedback for the listener to present; reset by the next emit.
  final ScreenResponse? response;

  /// Name as typed.
  final String name;

  /// Phone as typed.
  final String phone;

  /// Flipped on the first save attempt; until then no field turns red.
  final bool showErrors;

  /// True once the form was saved and the screen should close.
  final bool saved;

  /// Builds the state.
  const ProfileEditState({
    this.status = ScreenStatus.initial,
    this.response,
    this.name = '',
    this.phone = '',
    this.showErrors = false,
    this.saved = false,
  });

  /// Message for an empty name, or null when it is fine.
  String? get nameError => name.trim().isEmpty ? TrWords.vNameRequired.tr() : null;

  /// Message for an incomplete phone number, or null when it is fine.
  String? get phoneError => PhoneFormatter.isValid(phone) ? null : TrWords.coPPhoneBad.tr();

  /// Name error the FIELD should display — nothing before the first save attempt.
  String? get visibleNameError => showErrors ? nameError : null;

  /// Phone error the FIELD should display — nothing before the first save attempt.
  String? get visiblePhoneError => showErrors ? phoneError : null;

  /// Copies the state, resetting [response] unless a new one is passed so the same message can fire again.
  ProfileEditState copyWith({
    ScreenStatus? status,
    Object? response = _absent,
    String? name,
    String? phone,
    bool? showErrors,
    bool saved = false,
  }) => ProfileEditState(
    status: status ?? this.status,
    response: identical(response, _absent) ? null : response as ScreenResponse?,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    showErrors: showErrors ?? this.showErrors,
    saved: saved,
  );

  @override
  List<Object?> get props => [status, response, name, phone, showErrors, saved];
}
