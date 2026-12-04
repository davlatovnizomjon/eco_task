# Notifications (admin) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

### `NotificationsRepository.getInbox` — GET `notifications?group=…`

- [ ] Success: `all`, `unread`, `review`, `deadlines`, `expenses` → 200 with a paged list with `unread`; the parsed model matches the payload.
- [ ] Auth error: missing/expired token → 401 → `UnAuthorizedResponse`; the screen shows the “Sessiya tugadi” state (or the dialog) and the session stays until the user presses “Qayta kirish” (OK), which clears it and opens sign-in.
- [ ] Values: `unread` equals the number of entries with `isRead = false`; every kind renders with its own icon, color and localized title/body.
- [ ] Paging: opening the list issues exactly ONE request for page 1 (`pageSize` = the repository constant); the next page is requested only when scrolling near the end; pull-to-refresh reloads page 1 and resets the list.
- [ ] Cached-first: reopening the screen shows the cached data immediately (no loading flicker), then the fresh data replaces it; a failed refresh keeps the cache and shows the error dialog.

### `NotificationsRepository.markRead` — POST `notifications/read`

- [ ] Success: one id and no id (all) → 200 with the entries become read and the badge decreases; the parsed model matches the payload.
- [ ] Auth error: missing/expired token → 401 → `UnAuthorizedResponse`; the screen shows the “Sessiya tugadi” state (or the dialog) and the session stays until the user presses “Qayta kirish” (OK), which clears it and opens sign-in.

## 2. Mobile/Web Integration Test

- [ ] Open from the dashboard bell; switch the chips (Hammasi, O‘qilmagan N, Tekshiruv, Muddatlar, Xarajatlar), tap “O‘qildi” (mark all read), tap a row (marks it read and opens review → tasks tab, expense → expenses, request → clients).
- [ ] Run on a real or emulated Android/iOS device with `AppConfig.useMockData = true` and again against the live API.

## 3. UI Test

- [ ] No overflow or clipping at a small phone width (320 px) and a tablet width (768 px); long names and translated strings truncate with an ellipsis.
- [ ] Light and dark themes both read correctly; switching the theme in the profile repaints this screen without losing its state.
- [ ] Uzbek Latin, Uzbek Cyrillic and Russian all render without missing keys or layout breaks.
- [ ] The design matches the `Eco Tasks — mobile app` board of this screen 1:1 (sizes, colors, radii, icons) in light and dark themes.
- [ ] Boards 1.14–1.20: two tabs (Hammasi / O‘qilmagan) as a rounded segmented control under the header (soft track, one raised white thumb with a green label) — tapping a segment slides the thumb to it in about 260 ms while the label colours fade and the list switches, and the labels stay on one line at 320 px; a bordered card per entry with a bold title, green time and dot while unread and a two-line message; tapping a card marks it read and opens a sheet with the whole message (and “Ochish” when the entry points at a screen); the checks action in the bar is dimmed when nothing is unread; empty (all / unread) and error states with the matching tile and retry.

## 4. Logical/Business Test

- [ ] The bell badge and the unread tab stay in sync after reading; “mark all read” empties the unread tab at once.

## 5. New design (board 1.10)

- [ ] Flat rows (see board 1.10 below), no tabs and no sheet; a tap marks the row read and opens its task (or the clients list for a request).
- [ ] Board 1.10: flat white rows closed by hairlines (no cards, no icon tiles): an unread row has a green dot, a tinted background and a bold title, the time at the right (“15:10”, “Kecha”, “20-noyabr”) and the message in gray under it. The header has the “mark all read” check, gray while nothing is unread and absent on an empty inbox. A tap marks the row read IN PLACE (no spinner, no reload) and opens its task; the bell badge follows.
