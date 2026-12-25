# Navigation map — Eco Tasks

Router: `lib/presentation/routes/coordinator.dart` (`go_router`, paths in `entity/routes.dart`).
Redirect: guests stay on the sign-in screen; signed-in users are moved off it to `/home`. Each role owns its UI folder
(`pages/admin|manager|worker|client`) with a route table `<role>_routes.dart` (`<role>Routes` = paths it serves,
`<role>Screen(route, state)` = its screen); the router picks the table by the signed-in role and sends a role home
for a path it does not serve. The selected section of a role shell is `homeTab` (`routes/home_tab.dart`), not a route.

`lib/presentation/pages/` holds ONLY `auth/` (shared) and the four role folders. Every role folder has `main/` (the
role shell + its bloc) and its own copy of each feature it uses (each with bloc, screens, `test.md`).

Screens
 ├─ AuthScreen [Path: '/sign-in'] (auth/presentation/auth_screen.dart)
 ├─ Home [Path: '/home'] — `<role>/main/presentation/<role>_shell.dart`
 │   ├─ AdminShell (admin/main): ONE home page, the task list (tasks/) — no tab bar, no dashboard: header (burger, “Vazifalar”, bell, “+”), search + status filter, the round general-chat button (`ChatFab`); the burger opens `AdminDrawer` (Hisobot → '/reports', Sozlamalar → '/settings', Profilni tahrirlash, Til popover, Chiqish); every other screen is pushed
 │   ├─ ManagerShell (manager/main): the floating bottom tab bar (`FloatingTabBar`) with five sections — the admin's former layout (its own copy of every
 │   │   feature); every other screen is pushed
 │   ├─ WorkerShell (worker/main): the same floating bottom tab bar as the admin — dashboard/ (Asosiy), tasks/ (Vazifa), chat/, reports/ (Statistika), profile/
 │   └─ ClientShell (client/main): ONE home page, no tab bar — header (avatar, greeting, “+” new order, menu), the active orders (main/…/main_orders; with none, a “Buyurtma berish” button in the empty state); the left menu opens Profil, Arxiv, Bildirishnomalar, Dispetcher (sheet), Maxfiylik siyosati (web page) and Biz haqimizda, and signs out
 Screens served per role (same paths, each role's own implementation):
 ├─ Admin: '/reports/:kind' (StatsScreen, reports/…/stats) '/my-tasks/:id' (MyTaskScreen, dashboard/…/my_task) '/my-tasks/:id/notes' (TaskNotesScreen) '/chat/new' '/chat/group' '/chat/:id' '/chat/:id/info' (ChatInfoScreen) '/chat/:id/edit' (GroupEditScreen) '/call/:id' (CallScreen; `new?conversation=&kind=` starts one, an id shows a ringing/live call) '/tasks/:id/chat' '/today' '/rating' '/clients' '/profile/edit'
 │   '/profile/login' '/tasks/new' '/tasks/:id' '/tasks/:id/edit'
 │   '/team' '/team/new' '/team/:id' '/team/:id/tasks' '/notifications' — the theme is a bottom sheet of the profile tab
 ├─ Manager: the admin's screen set without the owner-only parts — '/reports/:kind' (tasks, mine, clients, staff only) '/my-tasks/:id' '/my-tasks/:id/notes' '/chat/new' '/chat/group' '/chat/:id' '/chat/:id/info' '/chat/:id/edit' '/call/:id' '/tasks/:id/chat' '/today' '/rating' '/clients' '/profile/edit'
 │   '/profile/login' '/tasks/new' '/tasks/:id' '/tasks/:id/edit'
 │   '/team' (all / staff tabs) '/team/new' (staff role only) '/team/:id' '/team/:id/tasks' '/notifications' — the theme is a bottom sheet of the profile tab
 ├─ Worker: the admin's own-task/chat/call/notification screens only — '/tasks/:id' and '/my-tasks/:id' (both MyTaskScreen) '/my-tasks/:id/notes' '/today' '/chat/new' '/chat/group' '/chat/:id' '/chat/:id/info' '/chat/:id/edit' '/call/:id' '/tasks/:id/chat' '/profile/edit' '/profile/login' '/notifications'; the fourth tab is "Statistika" (StatsScreen, kind `mine`)
 └─ Client: '/tasks/new' (one-page order form) '/tasks/:id' (order details) '/tasks/:id/edit' (new orders only) '/tasks/:id/chat' (order chat) '/archive' (ArchiveScreen, archive/) '/notifications' '/profile/edit' '/about'

Sheets and dialogs are not routes: `TasksFilterDialog`, `AssigneeFilterDialog`, `TaskAssigneesDialog`, `DueDateDialog` (admin, manager), `RisingPage` (`routes/rising_page.dart`) is the bottom-up transition of the client's new-order page; `DateTimeSheet` (shared date-and-time picker, `public/dialogs/`, used by the client order form), `RoleFilterSheet`,
`ThemeSheet`, `TaskFailSheet`, `AddressSheet`, `ResponsibleSheet`, `CancelSheet`, `TeamSheet` and `TaskMenu` (admin task details), `NotificationSheet` (admin and client, feature-local), `MapsSheet`, `MessageActionsSheet`, `MemberPickerSheet` (admin and manager, feature-local); `TaskProgressDialog`, `TaskCommentDialog` (worker, feature-local);
`DispatcherSheet` (own bloc; used by the admin, manager and worker profiles, the client menu and the maintenance screen), `RejectDialog`, `PublicDialog`, `ConfirmDialog`, `ActionMenu`, `PhotoViewer`, `DocumentViewer`, `DateRangeDialog` (`public/dialogs/`).
