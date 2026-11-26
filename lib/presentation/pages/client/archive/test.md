# Archive (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `GET tasks?status=done,fail,canc&sort=created` (its own `ArchiveBloc`); page 1 is ONE request; the next page only near the end.
- [ ] Auth error → 401 → sign-in; a client only receives their own orders.
- [ ] Cached-first: reopening shows the cached cards at once, then the fresh page.

## 2. Mobile/Web Integration Test

- [ ] Menu → Arxiv: closed orders newest first under the title “Arxiv”; loading shows skeleton cards.
- [ ] Empty archive shows “Arxiv bo‘sh”; a failed first load shows the error state of its kind with a retry button.
- [ ] A tap opens the order (no edit or cancel in its menu); pull-to-refresh keeps the old cards until the fresh page 1 arrives.

## 3. UI Test

- [ ] No overflow at 320 px; both themes read correctly; accent and pill colors: Bajarildi green, Bekor qilindi red.
