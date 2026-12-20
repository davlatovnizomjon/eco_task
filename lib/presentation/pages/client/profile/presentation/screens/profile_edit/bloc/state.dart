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

  /// Phone as typed: only the part after the country code.
  final String phone;

  /// Name the form was opened with.
  final String savedName;

  /// Phone part the form was opened with.
  final String savedPhone;

  /// True after a save attempt until the name is typed in again; only then may the name field be red.
  final bool showNameError;

  /// The same for the phone field.
  final bool showPhoneError;

  /// True while a new photo is being uploaded.
  final bool uploading;

  /// True once the form was saved and the screen should close.
  final bool saved;

  /// Builds the state.
  const ProfileEditState({
    this.status = ScreenStatus.initial,
    this.response,
    this.name = '',
    this.phone = '',
    this.savedName = '',
    this.savedPhone = '',
    this.showNameError = false,
    this.showPhoneError = false,
    this.saved = false,
    this.uploading = false,
  });

  /// True once the name or the phone differs from what is saved. Spaces around the name and the grouping of the digits
  /// do not count as a change.
  bool get changed =>
      name.trim() != savedName.trim() || PhoneFormatter.digitsOf(phone) != PhoneFormatter.digitsOf(savedPhone);

  /// "Saqlash" is enabled only for something new that is also valid: a name of at least one character and all nine
  /// digits of the phone.
  bool get canSave => changed && nameError == null && phoneError == null;

  /// Message for an empty name, or null when it is fine.
  String? get nameError => name.trim().isEmpty ? TrWords.vOwnNameRequired.tr() : null;

  /// The whole number: the country code the field shows plus the typed part.
  String get fullPhone => '${PhoneFormatter.countryPrefix}$phone';

  /// Message for an empty or an incomplete phone number, or null when it is fine.
  String? get phoneError {
    if (phone.trim().isEmpty) return TrWords.coPPhoneEmpty.tr();
    // All nine digits after the country code; the looser `PhoneFormatter.isValid` is meant for sign-in.
    return PhoneFormatter.digitsOf(phone).length == 9 ? null : TrWords.coPPhoneBad.tr();
  }

  /// Name error the FIELD should display — only between a save attempt and the next keystroke in it.
  String? get visibleNameError => showNameError ? nameError : null;

  /// Phone error the FIELD should display — only between a save attempt and the next keystroke in it.
  String? get visiblePhoneError => showPhoneError ? phoneError : null;

  /// Copies the state, resetting [response] unless a new one is passed so the same message can fire again.
  ProfileEditState copyWith({
    ScreenStatus? status,
    Object? response = _absent,
    String? name,
    String? phone,
    bool? showNameError,
    bool? showPhoneError,
    bool saved = false,
    bool? uploading,
  }) => ProfileEditState(
    status: status ?? this.status,
    response: identical(response, _absent) ? null : response as ScreenResponse?,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    savedName: savedName,
    savedPhone: savedPhone,
    showNameError: showNameError ?? this.showNameError,
    showPhoneError: showPhoneError ?? this.showPhoneError,
    saved: saved,
    uploading: uploading ?? this.uploading,
  );

  @override
  List<Object?> get props => [
    status,
    response,
    name,
    phone,
    savedName,
    savedPhone,
    showNameError,
    showPhoneError,
    saved,
    uploading,
  ];
}
