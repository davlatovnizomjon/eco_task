/// Pure JSON translation between the shapes the app's DTOs parse and the shapes
/// the Django backend (`backend/`, documented at `/api/docs/`) speaks.
///
/// Everything here is a stateless function over decoded JSON, so the mapping is
/// testable without a network. The only place that calls it is
/// `BackendDioClient`; repositories, blocs and screens never see backend JSON.
abstract final class BackendMapper {
  /// Backend task status → app `TaskStatus` name.
  static const _taskStatus = {
    'OPEN': 'fresh',
    'IN_PROGRESS': 'prog',
    'REVIEW': 'rev',
    'COMPLETED': 'done',
    'FAILED': 'fail',
    'CANCELED': 'canc',
  };

  /// Backend statuses of the "active" task list group.
  static const activeStatuses = 'OPEN,IN_PROGRESS,REVIEW';

  /// Backend statuses of the "history" task list group.
  static const closedStatuses = 'COMPLETED,FAILED,CANCELED';

  /// App `TaskStatus` name → backend status.
  static String backendStatus(String appStatus) =>
      _taskStatus.entries.firstWhere((e) => e.value == appStatus, orElse: () => const MapEntry('OPEN', '')).key;

  /// Casts a decoded JSON object; a missing one (a slim list row has no creator) reads as empty.
  static Map<String, dynamic> _map(Object? json) => json is Map ? json.cast<String, dynamic>() : <String, dynamic>{};

  /// Avatar palette slot derived from the numeric account id (the backend has no colors).
  static int _color(Object? id) => (int.tryParse('$id') ?? 0) % 8;

  /// Display name of a backend user: full name, else the login.
  static String _name(Map<String, dynamic> user) {
    final full = '${user['full_name'] ?? ''}'.trim();
    return full.isNotEmpty ? full : '${user['username'] ?? user['id']}';
  }

  /// `User` / `UserBrief` → app `AppUser` JSON.
  static Map<String, dynamic> user(Object? json) {
    final u = _map(json);
    return {
      'id': '${u['id']}',
      'name': _name(u),
      'hasName': '${u['full_name'] ?? ''}'.trim().isNotEmpty,
      'phone': u['phone'] ?? '',
      'role': u['role'],
      'color': _color(u['id']),
      'team': u['address'] ?? '',
      'isOrg': u['is_org'] ?? false,
      'contactPerson': u['contact_person'] ?? '',
      'note': u['note'] ?? '',
      'specialty': u['specialty'] ?? '',
      'avatarUrl': u['avatar_url'] ?? '',
      'isVerified': u['is_verified'] ?? true,
    };
  }

  /// `User` / `UserBrief` → app `UserRef` JSON.
  static Map<String, dynamic> ref(Object? json) {
    final u = _map(json);
    return {
      'id': '${u['id']}',
      'name': _name(u),
      'color': _color(u['id']),
      if (u['role'] != null) 'role': u['role'],
      'avatarUrl': u['avatar_url'] ?? '',
      'phone': u['phone'] ?? '',
    };
  }

  /// `{token, refresh, user}` of `auth/login/` → app `AuthUser` JSON.
  static Map<String, dynamic> session(Object? json) {
    final body = _map(json);
    return {'token': body['token'], 'refresh': body['refresh'], 'user': user(body['user'])};
  }

  /// A DRF page `{count, results}` → app `PagedList` JSON, mapping every row with [item].
  static Map<String, dynamic> page(
    Object? json, {
    required int page,
    required int pageSize,
    required Object? Function(Object?) item,
  }) {
    final body = _map(json);
    final total = (body['count'] as num?)?.toInt() ?? 0;
    return {
      'items': [for (final row in body['results'] as List) item(row)],
      'page': page,
      'lastPage': total == 0 ? 1 : (total / pageSize).ceil(),
      'total': total,
    };
  }

  /// Backend `Task` (+ optional history and comments of the detail view) → app `TaskModel` JSON.
  static Map<String, dynamic> task(
    Object? json, {
    List<dynamic> history = const [],
    List<dynamic> comments = const [],
  }) {
    final t = _map(json);
    final rows = [for (final h in history) _map(h)]
      ..sort((a, b) => '${b['created_at']}'.compareTo('${a['created_at']}'));
    // The result text travels with the move that finished the work.
    final submitted = rows.where((h) => h['to_status'] == 'COMPLETED').firstOrNull;
    final value = double.tryParse('${t['agreed_value'] ?? ''}');
    final canceled = rows.where((h) => h['to_status'] == 'CANCELED' || h['to_status'] == 'FAILED').firstOrNull;
    final dueTime = '${t['due_time'] ?? ''}';
    int? money(String key) => double.tryParse('${t[key] ?? ''}')?.round();
    return {
      'id': '${t['id']}',
      'title': t['title'],
      'description': t['description'] ?? '',
      'createdBy': ref(t['creator']),
      'status': _taskStatus['${t['status']}'] ?? 'fresh',
      'priority': '${t['priority'] ?? 'MEDIUM'}'.toLowerCase(),
      'due': t['due_date'] == null ? '${t['created_at']}' : '${t['due_date']}${dueTime.isEmpty ? '' : 'T$dueTime'}',
      'hasTime': dueTime.isNotEmpty,
      'reward': value?.round() ?? 0,
      'priceHidden': !t.containsKey('agreed_value'),
      'result': submitted == null ? '' : submitted['reason'] ?? '',
      'submittedAt': submitted?['created_at'],
      'assignees': [
        for (final a in (t['assignees'] as List? ?? const [])) {'user': ref(a), 'share': 0, 'done': 0},
      ],
      'comments': [
        for (final c in comments)
          {'user': ref(_map(c)['author']), 'text': _map(c)['body'], 'at': _map(c)['created_at']},
      ],
      'log': [for (final h in rows) logEntry(h)],
      'client': '${t['client_name'] ?? ''}'.isNotEmpty
          ? t['client_name']
          : (t['client'] == null ? '' : _name(_map(t['client']))),
      'clientIsOrg': t['client_is_org'] ?? false,
      'address': t['address'] ?? '',
      'remindAt': t['remind_at'],
      'createdAt': t['created_at'],
      'currency': '${t['currency'] ?? 'USD'}'.toLowerCase(),
      'attachments': t['attachments'] ?? const [],
      'number': t['number'] ?? 0,
      'latitude': double.tryParse('${t['latitude'] ?? ''}'),
      'longitude': double.tryParse('${t['longitude'] ?? ''}'),
      'clientId': t['client'] == null ? '' : '${_map(t['client'])['id']}',
      'clientPhone': t['client_phone'] ?? '',
      'clientPaid': money('client_paid'),
      'expense': money('expense_amount'),
      'finishCurrency': '${t['finish_currency'] ?? ''}'.toLowerCase(),
      'cancelReason': canceled == null ? '' : '${canceled['reason'] ?? ''}',
    };
  }

  /// Backend statistics answer → app `StatsReport` JSON (snake_case people rows become the app's names).
  static Map<String, dynamic> stats(Object? json) {
    final s = _map(json);
    Map<String, dynamic> person(Object? p) {
      final r = _map(p);
      return {'user': ref(r['user']), 'isOrg': r['is_org'] ?? false, 'date': r['date'], 'a': r['a'], 'b': r['b']};
    }

    num n(Object? v) => v is num ? v : (double.tryParse('${v ?? 0}') ?? 0);
    return {
      'total': n(s['total']),
      'delta': s['delta'],
      'previous': n(s['previous']),
      'a': n(s['a']),
      'b': n(s['b']),
      'split': s['split'] ?? const [],
      'bars': [for (final v in (s['bars'] as List? ?? const [])) n(v)],
      'plan': n(s['plan']),
      'facts': [for (final v in (s['facts'] as List? ?? const [])) n(v)],
      'people': [for (final p in (s['people'] as List? ?? const [])) person(p)],
      'everyone': [for (final p in (s['everyone'] as List? ?? const [])) person(p)],
    };
  }

  /// Backend dashboard answer plus the head counts → app `DashboardSummary` JSON.
  static Map<String, dynamic> dashboard(Object? json) {
    final d = _map(json);
    return {
      'total': d['total'],
      'inProgress': d['in_progress'],
      'completed': d['completed'],
      'canceled': d['canceled'],
      'weekTotal': d['week_total'],
      'weekPercent': d['week_percent'],
      'weekDelta': d['week_delta'],
      'inReview': d['in_review'],
      'overdue': d['overdue'],
      'pendingExpenses': 0,
      'pendingNew': d['pending_new'],
      'pendingClient': d['pending_client'],
      'dueToday': [for (final t in (d['due_today'] as List? ?? const [])) task(t)],
      'mine': [for (final t in (d['mine'] as List? ?? const [])) task(t)],
      'staffCount': d['staff_count'] ?? 0,
      'clientCount': d['client_count'] ?? 0,
      'team': [
        for (final row in (d['team'] as List? ?? const []))
          {
            'user': user(_map(row)['user']),
            'done': _map(row)['done'],
            'total': _map(row)['total'],
            'lateDays': 0,
            'onTime': _map(row)['done'],
          },
      ],
    };
  }

  /// One backend `TaskHistory` row → app `LogEntry` JSON.
  static Map<String, dynamic> logEntry(Map<String, dynamic> h) {
    final from = '${h['from_status']}';
    final kind = switch ('${h['to_status']}') {
      'OPEN' => from == 'REVIEW' ? 'confirmed' : 'created',
      'IN_PROGRESS' => 'started',
      // A client's order is born waiting for confirmation.
      'REVIEW' => 'created',
      'COMPLETED' => 'done',
      'FAILED' => 'failed',
      _ => 'canceled',
    };
    return {'kind': kind, 'user': ref(h['actor']), 'at': h['created_at'], 'args': const <String>[]};
  }

  /// Backend `Notification` → app `NotificationModel` JSON.
  static Map<String, dynamic> notification(Object? json, {required String userId}) {
    final n = _map(json);
    final title = '${n['title']}';
    final task = _map(n['task_info']);
    final (kind, args) = switch ('${n['kind']}') {
      'task.assigned' => ('taskAssigned', [title.replaceFirst(RegExp(r'^You were assigned:\s*'), '')]),
      'task.status' => ('taskStatus', _statusArgs(title)),
      'chat.message' => ('chatMessage', [title.replaceFirst(RegExp(r'^New message from\s*'), '')]),
      'task.created' => ('orderCreated', [title.replaceFirst(RegExp(r'^Order created:\s*'), '')]),
      'task.confirmed' => ('orderConfirmed', [title.replaceFirst(RegExp(r'^Order confirmed:\s*'), '')]),
      'profile.verified' => ('profileVerified', const <String>[]),
      // Company announcements carry their own texts: the headline and, separately, the message.
      'promo' => ('promo', [title]),
      'app.update' => ('appUpdate', [title]),
      'task.client_order' => ('request', [title.replaceFirst(RegExp(r'^New client order:\s*'), ''), '']),
      _ => ('taskStatus', [title, '']),
    };
    return {
      'id': '${n['id']}',
      'userId': userId,
      'kind': kind,
      'at': n['created_at'],
      'titleArgs': args,
      'bodyArgs': kind == 'promo' || kind == 'appUpdate' ? ['${n['body'] ?? ''}'] : args,
      'isRead': n['read_at'] != null,
      'taskId': n['task'] == null ? '' : '${n['task']}',
      'taskCode': task['number'] == null ? '' : 'ECO-${task['number']}',
      'taskTitle': '${task['title'] ?? ''}',
      'client': '${task['client'] ?? ''}',
      'worker': '${task['worker'] ?? ''}',
      'reason': '${task['reason'] ?? ''}',
      'hasFigures': task['has_figures'] == true,
    };
  }

  /// Splits the backend sentence `"<title>: OPEN -> REVIEW"` into `[title, new status key]`.
  static List<String> _statusArgs(String title) {
    final match = RegExp(r'^(.*): (\w+) -> (\w+)$').firstMatch(title);
    if (match == null) return [title, ''];
    return [match.group(1)!, _taskStatus[match.group(3)] ?? ''];
  }

  /// `HH:MM` of [day], the form the backend time fields expect.
  static String time(DateTime day) => '${day.hour.toString().padLeft(2, '0')}:${day.minute.toString().padLeft(2, '0')}';

  /// `YYYY-MM-DD` of [day], the form the backend date filters expect.
  static String date(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
}
