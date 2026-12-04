# Dashboard (admin home)

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `GET reports/dashboard/` returns `total`, `in_progress`, `completed`, `canceled`, `week_total`, `week_percent`, `week_delta`, `pending_new`, `pending_client`; mock and live parse into the same model.
- [ ] One request fills the page: `GET reports/dashboard/` carries the numbers, `mine` (the admin's personal tasks: made by them, no client, nobody assigned, open, nearest deadline first, at most 3) and `staff_count` / `client_count`; there are no companion calls.
- [ ] 401 → sign-in; a failed first load shows the retry state; a failed refresh keeps the cached numbers.

## 2. Mobile/Web Integration Test

- [ ] Avatar opens the side menu; bell opens notifications.
- [ ] Efficiency card opens the reports tab; the four counters and both approval rows open the tasks tab.
- [ ] Quick actions open the new-task form, the employees list and the clients list.
- [ ] Swiping the own-tasks stack flips cards; pull-to-refresh reloads. The front card is the shared `TaskCard`.

## 3. UI Test

- [ ] Boards 1.1–1.6 of the `Eco Tasks — mobile app` canvas (page admin), light and dark, 320 px without overflow.
- [ ] No own tasks → the whole block is absent. No tasks at all → ring 0%, “Hali vazifa yo‘q”, grey zeros.
- [ ] Nothing waiting → “Hammasi joyida” card. Loading → the page keeps its shape (header, titles, tile captions are real) and only the values shimmer: the efficiency ring is empty with shimmering lines, each counter and the staff / client counts are shimmer blocks, the two approval rows are shimmer rows; no pull-to-refresh yet.

## 4. Logical/Business Test

- [ ] Weekly share = completed / tasks due this week (canceled and failed excluded); the pill shows the change against last week and is hidden when there is nothing to compare.
