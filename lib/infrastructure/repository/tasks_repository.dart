import 'package:flutter/foundation.dart';

import '../common/api_cache.dart';
import '../common/api_links.dart';
import '../dto/models/paged_list.dart';
import '../dto/models/task_draft.dart';
import '../dto/models/task_model.dart';
import '../dto/models/task_query.dart';

import 'package:eco_task/infrastructure/common/dio_client.dart';

/// All task reads and writes: lists, details, calendar and every task action.
/// Provided once at the app root; screens reach it through their blocs.
class TasksRepository {
  /// Rows per page on every task list (fills a tall screen with a little spare).
  static const pageSize = 20;

  /// Counts the writes made through this repository; a list that outlives a screen listens and reloads itself.
  final changes = ValueNotifier<int>(0);

  /// Cached first page of [query], or an empty page when nothing is cached.
  PagedList<TaskModel> cachedTasks(TaskQuery query) =>
      ApiCache.read<PagedList<TaskModel>>(query.cacheKey) ?? const PagedList();

  /// Loads page [page] of [query]; page 1 refreshes the cache.
  Future<PagedList<TaskModel>> getTasks(TaskQuery query, {int page = 1}) async {
    final response = await dioClient.get(ApiLinks.tasks, queryParameters: query.toParams(page, pageSize));
    final result = PagedList.fromJson(response.data as Map<String, dynamic>, TaskModel.fromJson);
    return page == 1 ? ApiCache.write(query.cacheKey, result) : result;
  }

  /// Cached task [id], or null when it was never opened.
  TaskModel? cachedTask(String id) => ApiCache.read<TaskModel>('task|$id');

  /// Loads task [id] with its expenses, comments and log.
  Future<TaskModel> getTask(String id) async {
    final response = await dioClient.get(ApiLinks.task(id));
    return ApiCache.write('task|$id', TaskModel.fromJson(response.data as Map<String, dynamic>));
  }

  /// Parses a mutation answer, drops every cached list and announces the change.
  TaskModel _changed(Object? data) {
    ApiCache.invalidate();
    changes.value++;
    return TaskModel.fromJson(data as Map<String, dynamic>);
  }

  /// Creates a task from [draft].
  Future<TaskModel> createTask(TaskDraft draft) async =>
      _changed((await dioClient.post(ApiLinks.tasks, data: draft.toJson())).data);

  /// Replaces the editable fields of task [id] with [draft].
  Future<TaskModel> editTask(String id, TaskDraft draft) async =>
      _changed((await dioClient.put(ApiLinks.task(id), data: draft.toJson())).data);

  /// Cancels task [id]; a client gives the [reason] the dispatcher reads.
  Future<TaskModel> cancelTask(String id, {String reason = ''}) async =>
      _changed((await dioClient.post(ApiLinks.taskCancel(id), data: {'reason': reason})).data);

  /// Removes the comment at position [index] of task [id].
  Future<TaskModel> deleteComment(String id, int index) async =>
      _changed((await dioClient.delete(ApiLinks.taskComment(id, index))).data);

  /// Closes task [id] as failed with the [reason] the performer gives.
  Future<TaskModel> failTask(String id, String reason) async =>
      _changed((await dioClient.post(ApiLinks.taskFail(id), data: {'reason': reason})).data);

  /// Deletes task [id] for good and drops every cached list.
  Future<void> deleteTask(String id) async {
    await dioClient.delete(ApiLinks.task(id));
    ApiCache.invalidate();
    changes.value++;
  }

  /// Adds a comment to task [id].
  Future<TaskModel> addComment(String id, String text) async =>
      _changed((await dioClient.post(ApiLinks.taskComments(id), data: {'text': text})).data);

  /// Completes task [id] with the result text.
  Future<TaskModel> submitResult(String id, String text) async =>
      _changed((await dioClient.post(ApiLinks.taskSubmit(id), data: {'text': text})).data);

  /// Completes task [id] on behalf of the company.
  Future<TaskModel> approve(String id) async => _changed((await dioClient.post(ApiLinks.taskApprove(id))).data);

  /// Confirms a client's new order, so workers can take it.
  Future<TaskModel> confirm(String id) async => _changed((await dioClient.post(ApiLinks.taskConfirm(id))).data);

  /// Takes the free task [id]: the signed-in worker becomes its performer and the work starts.
  Future<TaskModel> take(String id) async => _changed((await dioClient.post(ApiLinks.taskTake(id))).data);

  /// Clears the cache (called on sign-out and from tests).
  void dispose() => ApiCache.invalidate();
}
