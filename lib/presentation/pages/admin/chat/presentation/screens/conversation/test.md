# Conversation (admin)

A plan for an AI to execute against; nothing here is run unless the user asks.

- [ ] Header “Chat” with “N onlayn”; tap or menu opens “A’zolar” (online first, roles).
- [ ] Menu: search, files, mute/unmute, members. Task chats have no menu.
- [ ] Message long-press: reply, copy, pin, edit (own), delete; pinned banner clears.
- [ ] Text, photo/file attach, hold-to-record voice; empty state and bubble skeleton; offline hint and retry.
- [ ] Boards 3.1–3.10: the header has a round group tile; the page is white; others' bubbles are gray with a 32 px avatar. A long press blurs the screen, keeps the message in view and opens a panel (reply, copy, pin/unpin “Qadash”, edit for own, delete in red). The pinned strip (“Qadalgan xabar”, green edge, pin glyph) has no close button; the pin is removed from the message menu.
- [ ] Input bar: upright clip, 44 px field and round button — microphone while empty (hold to record), send plane while typing. While recording the field becomes a red dot, the clock and “Bekor qilish uchun suring”; the button grows into a haloed 76 px circle, turns red when slid left to cancel. Loading shows the full page: header with a shimmering subtitle, bubble skeleton and the bar.
- [ ] The “A’zolar” sheet has a close X and the “N a’zo · N onlayn” caption with a green online count. Location messages (board 3.1) are not supported yet.
- [ ] The paperclip opens a sheet: camera, gallery, document and “Joylashuv”. “Joylashuv” reads the phone's position (permission asked once; refused or location off → toast “Joylashuvni aniqlab bo‘lmadi…”), looks up an address line and sends a location message: `POST conversations/{id}/messages/` or the socket frame `message.send` with `latitude`, `longitude`, `place`; the message carries `location {latitude, longitude, place}`. Its bubble shows the drawn map with a red pin (a tap opens the maps app) and the address line. One coordinate alone, or one out of range, gives 400.
- [ ] Voice note: slide up while holding (the lock hint above the button) to lock; lifting the finger then keeps recording, a trash button drops it and the round button sends it. Slide left cancels as before.
