# Notifications (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `GET notifications/` (paged) and `POST notifications/read/`; kinds `task.created`, `task.confirmed`, `profile.verified` map to the three entry types.
- [ ] Auth error → 401 → sign-in; a failed load shows the retry state.

## 2. Mobile/Web Integration Test

- [ ] Menu → Bildirishnomalar: entries with a tile, title and time, message and an unread dot; the check button marks all read and the menu badge drops to 0.
- [ ] Tapping an entry opens its sheet and marks it read; an order entry offers “Buyurtmaga o‘tish” (opens that order); “Profil tasdiqlandi” offers “Buyurtma berish”.
- [ ] Creating an order adds “Buyurtma yaratildi”; staff confirming it adds “Buyurtma tasdiqlandi”; verifying the profile adds “Profil tasdiqlandi”.
- [ ] Empty list shows “Hozircha xabar yo‘q”.

## 3. UI Test

- [ ] No overflow at 320 px; both themes read correctly.
