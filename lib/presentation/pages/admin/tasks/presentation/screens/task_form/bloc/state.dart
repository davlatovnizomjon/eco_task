part of 'bloc.dart';

/// Sentinel that lets `copyWith` tell "leave this field alone" apart from "set it to null".
const _absent = Object();

/// Everything the task form renders itself from.
class TaskFormState extends Equatable {
  /// `loading` while the task loads (edit) or the save runs; `success` otherwise.
  final ScreenStatus status;

  /// One-shot feedback for the listener to present; reset by the next emit.
  final ScreenResponse? response;

  /// Why the last load failed (kept until the next failure); the error state describes it. Null before any failure.
  final ScreenResponse? failure;

  /// Account id of the picked client; empty when none.
  final String clientId;

  /// Name of the client; empty for an internal task.
  final String clientName;

  /// Employees picked for the task.
  final List<UserRef> staff;

  /// Priority kept while editing (the form does not show it).
  final TaskPriority priority;

  /// Raw title text.
  final String title;

  /// Raw description text.
  final String description;

  /// Raw address text.
  final String address;

  /// Day and time picked; null until they pick one.
  final DateTime? due;

  /// Raw price text (thousands-formatted).
  final String reward;

  /// Currency of the price: `uzs` or `usd`.
  final String currency;

  /// Photos already uploaded for this task, in upload task.
  final List<FileAttachment> attachments;

  /// True while a picked photo is being uploaded.
  final bool uploading;

  /// Flipped on the first submit attempt; until then no field turns red.
  final bool showErrors;

  /// True while the save request runs (the send button spins and the fields lock).
  final bool sending;

  /// One-shot: the task was saved and the screen should close.
  final bool saved;

  /// Builds the initial state.
  const TaskFormState({
    this.status = ScreenStatus.initial,
    this.response,
    this.failure,
    this.title = '',
    this.priority = TaskPriority.medium,
    this.staff = const [],
    this.clientName = '',
    this.clientId = '',
    this.description = '',
    this.address = '',
    this.due,
    this.reward = '',
    this.currency = 'uzs',
    this.attachments = const [],
    this.uploading = false,
    this.showErrors = false,
    this.sending = false,
    this.saved = false,
  });

  /// Validation message for the title, independent of [showErrors].
  String? get titleError => title.trim().isEmpty ? TrWords.clNeedsName.tr() : null;

  /// Validation message for the address, independent of [showErrors].
  String? get addressError => null;

  /// Validation message for the date, independent of [showErrors].
  String? get dueError => due == null ? TrWords.coNeedsWhen.tr() : null;

  /// First reason the form cannot be sent yet, or null when it can.
  String? get firstError => titleError ?? addressError ?? dueError;

  /// Title error the FIELD should display — nothing before the first submit.
  String? get visibleTitleError => showErrors ? titleError : null;

  /// Address error the FIELD should display — nothing before the first submit.
  String? get visibleAddressError => showErrors ? addressError : null;

  /// Date error the FIELD should display — nothing before the first submit.
  String? get visibleDueError => showErrors ? dueError : null;

  /// Copies the state; [response] and [saved] reset unless passed, so each fires once per emit.
  TaskFormState copyWith({
    ScreenStatus? status,
    Object? response = _absent,
    ScreenResponse? failure,
    String? title,
    TaskPriority? priority,
    List<UserRef>? staff,
    String? clientName,
    String? clientId,
    String? description,
    String? address,
    DateTime? due,
    String? reward,
    String? currency,
    List<FileAttachment>? attachments,
    bool? uploading,
    bool? showErrors,
    bool? sending,
    bool saved = false,
  }) => TaskFormState(
    status: status ?? this.status,
    response: identical(response, _absent) ? null : response as ScreenResponse?,
    failure: failure ?? this.failure,
    title: title ?? this.title,
    priority: priority ?? this.priority,
    staff: staff ?? this.staff,
    clientName: clientName ?? this.clientName,
    clientId: clientId ?? this.clientId,
    description: description ?? this.description,
    address: address ?? this.address,
    due: due ?? this.due,
    reward: reward ?? this.reward,
    currency: currency ?? this.currency,
    attachments: attachments ?? this.attachments,
    uploading: uploading ?? this.uploading,
    showErrors: showErrors ?? this.showErrors,
    sending: sending ?? this.sending,
    saved: saved,
  );

  @override
  List<Object?> get props => [
    status,
    response,
    failure,
    title,
    priority,
    staff,
    clientName,
    clientId,
    description,
    address,
    due,
    reward,
    currency,
    attachments,
    uploading,
    showErrors,
    sending,
    saved,
  ];
}
