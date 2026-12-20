# Archive (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `GET tasks?status=done,fail,canc&sort=created` (its own `ArchiveBloc`); page 1 is ONE request; the next page only near the end.
- [ ] Auth error → 401 → sign-in; a client only receives their own orders.
- [ ] Cached-first: reopening shows the cached cards at once, then the fresh page.

## 2. Mobile/Web Integration Test

- [ ] Menu → Buyurtmalar tarixi: closed orders newest first under that title and three tabs “Hammasi / Bajarilgan / Bekor qilingan” (the last one includes failed orders); loading shows skeleton cards.
- [ ] Tabs change only by tapping; swiping left or right does nothing. Each tab sends its own request (`status=done` or `status=fail,canc`) when first opened, keeps its cards and scroll position when you come back, and pages by 20.
- [ ] An empty tab shows the history glyph, “Hozircha tarix bo‘sh” and “Bajarilgan va bekor qilingan buyurtmalar shu yerda ko‘rinadi” under the tabs; it has no pull-to-refresh; a failed first load shows the error state of its kind with a retry button.
- [ ] A tap opens the order (no edit or cancel in its menu); pull-to-refresh keeps the old cards until the fresh page 1 arrives.

## 3. UI Test

- [ ] The selected tab is a green thumb with a white label (48 px control, 15 px labels); 12 px from the app bar to the tabs, 12 px from the tabs to the first card, 12 px between cards.
- [ ] No overflow at 320 px; both themes read correctly; accent and pill colors: Bajarildi green, Bekor qilindi red.
- [ ] While the next page loads, the spinner under the list is the platform’s own: the gray wheel on iOS, the green ring on Android.
- [ ] Scrolling the list down folds the tab bar away (about 450 ms, both ways); the first scroll up brings it back (also in the middle of the list). Changing the tab shows it again; a list barely longer than the screen never hides it.
