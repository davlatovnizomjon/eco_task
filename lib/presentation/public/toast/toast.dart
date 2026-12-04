/// Public surface of the toast feature: the [AppToast] look and the `showToast` function every screen calls.
///
/// It owns no repository or bloc: a toast is a one-shot overlay entry.
library;

export 'package:eco_task/domain/common/enums/toast_kind.dart';

export 'app_toast.dart';
export 'toast_helpers.dart';
