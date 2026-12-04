/// The admin's report tab in one answer: money in one currency, the task split, the value of unfinished tasks and the
/// finished tasks per month of one year.
class ReportOverview {
  /// Currency of every amount: `USD` or `UZS`.
  final String currency;

  /// Money paid by clients for finished tasks.
  final double income;

  /// Money spent on those tasks.
  final double expense;

  /// `income − expense`.
  final double profit;

  /// All tasks.
  final int total;

  /// Finished tasks.
  final int done;

  /// New, waiting and in-progress tasks.
  final int active;

  /// Canceled and failed tasks.
  final int canceled;

  /// Agreed price of the tasks that are not finished.
  final double unfinishedValue;

  /// Year of [monthly].
  final int year;

  /// Year of the oldest task: the year switch stops there.
  final int firstYear;

  /// The current calendar year: the year switch stops there too.
  final int currentYear;

  /// Finished tasks per month of [year], January first (twelve numbers).
  final List<int> monthly;

  /// Builds an overview.
  const ReportOverview({
    required this.currency,
    required this.income,
    required this.expense,
    required this.profit,
    required this.total,
    required this.done,
    required this.active,
    required this.canceled,
    required this.unfinishedValue,
    required this.year,
    required this.firstYear,
    required this.currentYear,
    required this.monthly,
  });

  /// Parses the API answer of `reports/overview/`.
  factory ReportOverview.fromJson(Map<String, dynamic> json) {
    double number(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? 0}') ?? 0;
    final tasks = (json['tasks'] as Map? ?? const {}).cast<String, dynamic>();
    int count(String key) => (tasks[key] as num?)?.toInt() ?? 0;
    return ReportOverview(
      currency: '${json['currency'] ?? 'USD'}'.toUpperCase(),
      income: number(json['income']),
      expense: number(json['expense']),
      profit: number(json['profit']),
      total: count('total'),
      done: count('done'),
      active: count('active'),
      canceled: count('canceled'),
      unfinishedValue: number(json['unfinished_value']),
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      firstYear: (json['first_year'] as num?)?.toInt() ?? DateTime.now().year,
      currentYear: (json['current_year'] as num?)?.toInt() ?? DateTime.now().year,
      monthly: [for (final v in (json['monthly'] as List? ?? const [])) (v as num).toInt()],
    );
  }

  /// True when the year holds no finished task at all.
  bool get monthlyEmpty => monthly.every((v) => v == 0);
}
