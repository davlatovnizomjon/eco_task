# New and edit order form (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `POST tasks/` with title, description, address, `due_date`, `due_time`, `agreed_value`, `currency`, `attachment_ids`; an unverified client gets 403 `profile_not_verified`.
- [ ] `PATCH tasks/{id}/` works only while the order is Yangi; later → 403 and the error dialog.
- [ ] Photo upload: `POST files/`; more than 10 photos is refused with the limit message.
- [ ] A pin needs both coordinates (400 otherwise).

## 2. Mobile/Web Integration Test

- [ ] One page: Sarlavha, Tavsif, Rasmlar, Manzil, Sana va vaqt, Narxi (so‘m / $), “Yuborish”.
- [ ] Sending with an empty title, address or date shows the first reason and turns those fields red; nothing is sent.
- [ ] The date sheet: month calendar from today on, time slots 09:00–17:00 and “Tanlash”; the chosen moment shows as `24-noyabr, 10:00`.
- [ ] The price groups thousands while typing and the currency switch changes so‘m / $.
- [ ] Photos: the dashed camera tile adds a photo (camera or gallery), thumbnails have an “x”.
- [ ] While sending, the button spins and the fields lock; on success a toast says the order was sent and the page closes, the home list shows the new order.
- [ ] Edit opens filled from the order and the button says “Saqlash”.

## 3. UI Test

- [ ] No overflow at 320 px with the keyboard open; the send button stays reachable by scrolling.
- [ ] Both themes read correctly; every field has a visible label.
