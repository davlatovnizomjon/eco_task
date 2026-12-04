import 'person_stat.dart';
import 'task_model.dart';

/// Everything the boss dashboard renders in one answer.
class DashboardSummary {
  /// Results waiting for review.
  final int inReview;

  /// Overdue open tasks.
  final int overdue;

  /// Expenses waiting for a decision.
  final int pendingExpenses;

  /// New tasks waiting for the admin's approval before work starts.
  final int pendingNew;

  /// Tasks created by clients that wait for the admin's approval.
  final int pendingClient;

  /// Open tasks due today or already late, soonest first.
  final List<TaskModel> dueToday;

  /// Per-worker counters of the boss's scope.
  final List<PersonStat> team;

  /// The admin's own open tasks (no client, nobody assigned), nearest deadline first, at most three.
  final List<TaskModel> mine;

  /// Number of staff accounts the viewer may open.
  final int staffCount;

  /// Number of client accounts the viewer may open.
  final int clientCount;

  /// Number of all tasks in the viewer’s scope.
  final int total;

  /// Tasks being worked on (including review).
  final int inProgress;

  /// Completed tasks.
  final int completed;

  /// Canceled and failed tasks.
  final int canceled;

  /// Tasks due this week.
  final int weekTotal;

  /// Share of this week’s tasks that are completed, 0-100.
  final int weekPercent;

  /// Change of that share against the previous week.
  final int weekDelta;

  /// Builds the summary from its parts.
  const DashboardSummary({
    this.inReview = 0,
    this.overdue = 0,
    this.pendingExpenses = 0,
    this.pendingNew = 0,
    this.pendingClient = 0,
    this.dueToday = const [],
    this.team = const [],
    this.mine = const [],
    this.staffCount = 0,
    this.clientCount = 0,
    this.total = 0,
    this.inProgress = 0,
    this.completed = 0,
    this.canceled = 0,
    this.weekTotal = 0,
    this.weekPercent = 0,
    this.weekDelta = 0,
  });

  /// Parses the API object.
  factory DashboardSummary.fromJson(Map<String, dynamic> json) => DashboardSummary(
    total: (json['total'] as num?)?.toInt() ?? 0,
    inProgress: (json['inProgress'] as num?)?.toInt() ?? 0,
    completed: (json['completed'] as num?)?.toInt() ?? 0,
    canceled: (json['canceled'] as num?)?.toInt() ?? 0,
    weekTotal: (json['weekTotal'] as num?)?.toInt() ?? 0,
    weekPercent: (json['weekPercent'] as num?)?.toInt() ?? 0,
    weekDelta: (json['weekDelta'] as num?)?.toInt() ?? 0,
    inReview: (json['inReview'] as num?)?.toInt() ?? 0,
    overdue: (json['overdue'] as num?)?.toInt() ?? 0,
    pendingExpenses: (json['pendingExpenses'] as num?)?.toInt() ?? 0,
    pendingNew: (json['pendingNew'] as num?)?.toInt() ?? 0,
    pendingClient: (json['pendingClient'] as num?)?.toInt() ?? 0,
    dueToday: [for (final t in (json['dueToday'] as List? ?? const [])) TaskModel.fromJson(t as Map<String, dynamic>)],
    team: [for (final p in (json['team'] as List? ?? const [])) PersonStat.fromJson(p as Map<String, dynamic>)],
    mine: [for (final t in (json['mine'] as List? ?? const [])) TaskModel.fromJson(t as Map<String, dynamic>)],
    staffCount: (json['staffCount'] as num?)?.toInt() ?? 0,
    clientCount: (json['clientCount'] as num?)?.toInt() ?? 0,
  );
}
