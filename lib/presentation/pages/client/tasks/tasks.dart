/// Public surface of the order feature of the client: an order's details and the create / edit form. The order card and
/// its loading skeleton are the shared `TaskCard` and `TaskCardSkeleton` (`public/widgets/task_card.dart`). The repository
/// is app-wide (`TasksRepository`), so the feature owns only its blocs.
library;

export 'presentation/screens/task_detail/task_detail.dart';
export 'presentation/screens/task_form/task_form.dart';
