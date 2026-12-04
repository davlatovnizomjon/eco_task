# Reports (admin report tab)

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

### `ReportsRepository.getReport` — GET `reports?period=`

- [ ] Success: 200 with `counts`, `overdue`, `weekly`, `people`; used by the rating screen (this feature's bloc).
- [ ] Auth error: missing/expired token → 401 → `UnAuthorizedResponse`; the session is cleared.
- [ ] Cached-first: reopening shows the cached report immediately, then the fresh one.

(The six statistics screens have their own plan in `presentation/screens/stats/test.md`.)

## 2. Mobile/Web Integration Test

- [ ] The tab is the report page (boards 4.1–4.5): the income card, the task split and the monthly chart; its numbers have their own plan in `overview/test.md`, the download sheet in `presentation/dialogs/export_sheet/test.md`. The “Bajarilmagan vazifalar narxi” row opens the tasks tab.
- [ ] The old six statistics cards are no longer reachable from the tab (their screens stay in `presentation/screens/stats`).

## 3. UI Test

- [ ] Board 4.1: the large “Hisobot” title with a download action, a gradient income card (amount, currency chip, profit and expense cards), the “Vazifalar” card and the chart filling the rest above the floating tab bar. Board 4.2: the so‘m view shows amounts like `612,4 mln`.
- [ ] No overflow at 320 px; light and dark themes; uz, ru and en without missing keys.

## 4. Logical/Business Test

- [ ] The rating screen still loads its numbers through this feature's `ReportsBloc`.
