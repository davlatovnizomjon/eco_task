import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/media_picker.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/domain/common/enums/task_priority.dart';
import 'package:eco_task/infrastructure/dto/models/task_assignee.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';
import 'package:eco_task/infrastructure/dto/models/file_attachment.dart';
import 'package:eco_task/infrastructure/dto/models/task_draft.dart';
import 'package:eco_task/infrastructure/repository/files_repository.dart';
import 'package:eco_task/infrastructure/repository/tasks_repository.dart';
import 'package:eco_task/utils/formatters/money_formatter.dart';

part 'event.dart';
part 'state.dart';

/// Drives the task form: loads the task when editing, keeps every typed value, validates on submit and saves through
/// [TasksRepository].
class TaskFormBloc extends Bloc<TaskFormEvent, TaskFormState> {
  /// Data source of task writes; owned by the app root.
  final TasksRepository tasks;

  /// Id of the task being edited, or null when creating a new one.
  final String? editId;

  /// Uploads of the task's photos.
  final FilesRepository files;

  /// Most photos a task may carry (the server's limit).
  static const maxPhotos = 10;

  /// Wires the handlers of the form.
  TaskFormBloc({required this.tasks, required this.files, this.editId, String? defaultCurrency})
    : super(TaskFormState(currency: defaultCurrency ?? 'uzs')) {
    on<TaskFormStarted>(_onStarted);
    on<TaskFormClientChanged>((event, emit) => emit(state.copyWith(clientId: event.id, clientName: event.name)));
    on<TaskFormStaffChanged>((event, emit) => emit(state.copyWith(staff: event.people)));
    on<TaskFormTitleChanged>((event, emit) => emit(state.copyWith(title: event.value)));
    on<TaskFormDescriptionChanged>((event, emit) => emit(state.copyWith(description: event.value)));
    on<TaskFormAddressChanged>((event, emit) => emit(state.copyWith(address: event.value)));
    on<TaskFormDueChanged>((event, emit) => emit(state.copyWith(due: event.value)));
    on<TaskFormRewardChanged>((event, emit) => emit(state.copyWith(reward: event.value)));
    on<TaskFormCurrencyChanged>((event, emit) => emit(state.copyWith(currency: event.value)));
    on<TaskFormFilePicked>(_onFilePicked);
    on<TaskFormFileRemoved>(
      (event, emit) => emit(
        state.copyWith(
          attachments: [
            for (final a in state.attachments)
              if (a.id != event.id) a,
          ],
        ),
      ),
    );
    on<TaskFormSubmitted>(_onSubmitted);
  }

  /// When editing, fills the form from the task; creating starts empty.
  Future<void> _onStarted(TaskFormStarted event, Emitter<TaskFormState> emit) async {
    if (editId == null) {
      emit(state.copyWith(status: ScreenStatus.success));
      return;
    }
    emit(state.copyWith(status: ScreenStatus.loading));
    try {
      final task = await tasks.getTask(editId!);
      emit(
        state.copyWith(
          status: ScreenStatus.success,
          title: task.title,
          clientId: task.clientId,
          clientName: task.client,
          staff: [for (final a in task.assignees) a.user],
          priority: task.priority,
          description: task.description,
          address: task.address,
          due: task.due,
          reward: task.reward == 0 ? '' : MoneyFormatter.number(task.reward),
          currency: task.currency,
          attachments: task.attachments,
        ),
      );
    } catch (e) {
      final failed = e is ScreenResponse ? e : const UnExpectedErrorResponse();
      emit(state.copyWith(status: ScreenStatus.error, failure: failed, response: isNoInternet(failed) ? failed : null));
    }
  }

  /// Uploads a picked photo and appends it; the limit mirrors the server's.
  Future<void> _onFilePicked(TaskFormFilePicked event, Emitter<TaskFormState> emit) async {
    if (!event.file.contentType.startsWith('image/')) return;
    if (state.attachments.length >= maxPhotos) {
      emit(state.copyWith(response: MessageErrorResponse(TrWords.flLimit.tr())));
      return;
    }
    emit(state.copyWith(uploading: true));
    try {
      final stored = await files.uploadPicked(event.file);
      emit(state.copyWith(attachments: [...state.attachments, stored], uploading: false));
    } catch (e) {
      emit(
        state.copyWith(
          uploading: false,
          response: e is ScreenResponse ? e : MessageErrorResponse(TrWords.flFailed.tr()),
        ),
      );
    }
  }

  /// Validates, then creates or edits the task. A failed validation emits the FIRST invalid field's message and flips
  /// `showErrors`; nothing is sent.
  Future<void> _onSubmitted(TaskFormSubmitted event, Emitter<TaskFormState> emit) async {
    final invalid = state.firstError;
    if (invalid != null) {
      emit(state.copyWith(showErrors: true, response: MessageErrorResponse(invalid)));
      return;
    }
    emit(state.copyWith(sending: true, showErrors: true));
    final draft = TaskDraft(
      title: state.title.trim(),
      due: state.due!,
      hasTime: true,
      priority: state.priority,
      client: state.clientName,
      clientId: state.clientId,
      assignees: [for (final u in state.staff) TaskAssignee(user: u)],
      reward: MoneyFormatter.parse(state.reward),
      description: state.description.trim(),
      address: state.address.trim(),
      currency: state.currency,
      attachmentIds: [for (final a in state.attachments) a.id],
    );
    try {
      editId == null ? await tasks.createTask(draft) : await tasks.editTask(editId!, draft);
      emit(state.copyWith(sending: false, saved: true));
    } catch (e) {
      emit(state.copyWith(sending: false, response: e is ScreenResponse ? e : const UnExpectedErrorResponse()));
    }
  }
}
