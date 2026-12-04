# Notifications (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `GET notifications/` (paged) and `POST notifications/read/`; kinds `task.created`, `task.confirmed`, `profile.verified` map to the three entry types.
- [ ] Auth error → 401 → sign-in; a failed load shows the retry state.

## 2. Mobile/Web Integration Test

- [ ] Menu → Bildirishnomalar: separate cards with a tile, title and time, message; unread cards are tinted and carry a dot; the check button marks all read and the menu badge drops to 0.
- [ ] Creating an order adds “Buyurtma yaratildi”; staff confirming it adds “Buyurtma tasdiqlandi”; verifying the profile adds “Profil tasdiqlandi”.
- [ ] Empty list shows “Hozircha xabar yo‘q”.

## 3. UI Test

- [ ] No overflow at 320 px; both themes read correctly.
- [ ] Board 3.1: flat full-width rows without icons; unread rows are tinted with a 10 px green dot and a bold title; the time reads `15:10` today, “Kecha”, otherwise `20-noyabr`; the message is two lines at most; the last row has no hairline.
- [ ] Boards 3.2–3.6: the sheet has the title with the stamp “Bugun, 15:10” under it at the left, a close (X) button at the right, the whole message left-aligned and one wide button: order entries “Buyurtmaga o‘tish”, news and “profile verified” “Buyurtma berish”, new version “Yangilash” (opens the store link of `GET app-version/`; a missing or unopenable link shows an error toast). Other entries have no button. No order card. X, a swipe down or a tap outside closes it.
- [ ] Board 3.7: the bell tile, “Bildirishnomalar yo‘q” and its sentence; no “mark all read” button and no pull-to-refresh.
- [ ] An order status change to done reads “Buyurtma bajarildi”, to canceled or failed “Buyurtma bekor qilindi”. News (`promo`) and new-version (`app.update`) entries carry their headline and `body` from `GET notifications/`; nothing in the product creates them yet (no sending screen).
- [ ] Opening an unread entry (or “mark all read”) shows NO loading and reloads nothing: the sheet opens at once, `POST notifications/read/` goes in the background and, on success, only those rows lose the tint and dot and the menu badge drops. A failure keeps them unread and shows an error toast. Opening a read entry sends nothing.
