# Exceptions registry

Paths intentionally exempt from a rule. A row without an inline `// style-governor:exempt` marker in the file is not
valid. Two exceptions are registered.

| Path | Exempt from | Reason | Date |
|------|-------------|--------|------|
| lib/presentation/pages/client/profile/presentation/screens/profile_edit/bloc/bloc.dart | flutter-project-rules:validation-dialog | The owner asked for no dialog on this form: red fields with their messages are enough. | 2026-11-27 |
| lib/presentation/pages/client/about/presentation/about_screen.dart | flutter-project-rules:pull-to-refresh | The owner asked for no refresh indicator on the About page. | 2026-12-01 |
