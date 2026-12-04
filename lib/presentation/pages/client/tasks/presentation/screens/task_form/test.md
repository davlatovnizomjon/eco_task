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
- [ ] Photos: the dashed camera tile adds photos from the gallery, thumbnails have an “x”.
- [ ] While sending, the button spins and the fields lock; on success a toast says the order was sent and the page closes, the home list shows the new order.
- [ ] Edit opens filled from the order and the button says “Saqlash”.

## 3. UI Test

- [ ] No overflow at 320 px with the keyboard open; the send button stays reachable by scrolling.
- [ ] Both themes read correctly; every field has a visible label.
- [ ] Board 4.1: title, description, photos (a 72 px DASHED camera tile), address with a map-pin button at its right (it only shows the toast “Xaritadan belgilash tez orada qo‘shiladi” — there is no map picker yet), date and time, price; the “Yuborish” button is pinned at the bottom (34 px above the edge, above the keyboard when open) while the fields scroll.
- [ ] Date sheet (board 4.2, wheels): title with an X; three wheels — days from today for a year (“Sesh, 24-noy”), hours 00–23 and minutes 00/15/30/45 (hours and minutes loop); the middle row is large and bold on a gray band, the others fade; “Tanlangan: Payshanba, 26-noyabr · 10:00” follows the wheels; a new order starts on tomorrow 10:00, a reopened one on the picked moment; “Tanlash” returns it; X, swipe down outside the wheels or a tap outside close without a change.
- [ ] Opening a NEW order (“+”) the page rises from the bottom while fading in and sinks back on the back button or after sending (editing an order still slides in from the side; there is no swipe-back on the new-order page).
- [ ] Tapping so‘m / $ glides the green thumb to that side and the label colors cross-fade.
- [ ] Tapping the photo tile opens the gallery at once (several photos can be chosen): no sheet, no camera shot, no document. Cancelling adds nothing.
- [ ] The photo tile, each thumbnail and its “x” show a press (ink) effect, clipped to their shape.
