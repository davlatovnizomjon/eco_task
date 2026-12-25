import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/notification_kind.dart';
import 'package:eco_task/domain/common/enums/task_status.dart';
import 'package:eco_task/infrastructure/dto/models/notification_model.dart';

/// The admin inbox's own wording (boards 1.10, 1.11): finished and canceled tasks and new orders are named directly and
/// start with the task's code; every other entry keeps the shared texts.
extension AdminNotificationTexts on NotificationModel {
  /// Status the entry reports; null when it is not about a status.
  TaskStatus? get _status => kind == NotificationKind.taskStatus && bodyArgs.length > 1 && bodyArgs[1].isNotEmpty
      ? TaskStatus.fromJson(bodyArgs[1])
      : null;

  /// True for news of finished work.
  bool get isFinished => kind == NotificationKind.review || _status == TaskStatus.done;

  /// True for news of a canceled or failed task.
  bool get _isCanceled => _status == TaskStatus.canc || _status == TaskStatus.fail;

  /// Name of the task the entry is about.
  String get _task => taskTitle.isNotEmpty ? taskTitle : (bodyArgs.firstOrNull ?? '');

  /// `ECO-2041 · [text]`; only [text] when the code is unknown.
  String _coded(String text) => taskCode.isEmpty ? text : '$taskCode · $text';

  /// Headline.
  String get adminTitle => switch (kind) {
    NotificationKind.taskStatus when _status == TaskStatus.done => TrWords.admNtfDoneT.tr(),
    NotificationKind.taskStatus when _isCanceled => TrWords.admNtfCancT.tr(),
    NotificationKind.request => TrWords.admNtfOrderT.tr(),
    _ => kind.title(titleArgs),
  };

  /// Message of the card.
  String get adminBody => switch (kind) {
    NotificationKind.taskStatus when _status == TaskStatus.done => _coded(
      worker.isEmpty ? _task : TrWords.admNtfDoneB.tr(args: [worker]),
    ),
    NotificationKind.taskStatus when _isCanceled => _coded(reason.isEmpty ? _task : reason),
    NotificationKind.request when _task.isNotEmpty => _coded(
      '${client.isEmpty ? '' : '$client: '}$_task. ${TrWords.admNtfOrderHint.tr()}',
    ),
    _ => kind.body(bodyArgs),
  };

  /// Whole message of the opened entry.
  String get adminFullBody => kind == NotificationKind.taskStatus && _status == TaskStatus.done
      ? _coded(
          [
            '$_task.',
            if (worker.isNotEmpty) (hasFigures ? TrWords.admNtfDoneBillB : TrWords.admNtfDoneB).tr(args: [worker]),
            TrWords.admNtfDoneHint.tr(),
          ].join(' '),
        )
      : adminBody;
}
