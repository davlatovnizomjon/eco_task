# Order details (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `GET tasks/{id}` + `history/` + `comments/` build the order; the cancel reason is the reason of the CANCELED history row.
- [ ] Cancel: `POST tasks/{id}/transition/` `{to_status: CANCELED, reason}`; a blank reason is refused (400 `reason_required`) and shown on the sheet; a started order is refused (403/409) and the error dialog shows.
- [ ] Another client's order id → 404 (no existence leak).
- [ ] Responsible people carry `phone`; a worker never receives colleagues' phones.

## 2. Mobile/Web Integration Test

- [ ] Yangi order: the title card with photos (three thumbnails and `+N`), the facts card (Holati, Manzil, Narxi, Sana), no responsible card, no chat button; the “⋯” menu offers Ulashish, Tahrirlash, Bekor qilish.
- [ ] Ulashish copies the order summary to the clipboard and shows a toast.
- [ ] Bekor qilish opens the reason sheet: a blank reason turns the field red; a valid reason spins the button, closes the sheet and the order turns “Bekor qilindi” with the red “Bekor qilish sababi” card.
- [ ] Jarayonda order: one responsible person shows name, phone and a call button (`tel:`); several show stacked avatars and open the list sheet; the “Chat” button opens the order chat; the menu offers only Ulashish.
- [ ] Bajarildi / Bekor qilindi (from the archive): facts and people only; no chat, no edit, no cancel.
- [ ] Manzil row opens the address sheet; with a map pin it also offers “Xaritada ochish”.
- [ ] A photo opens the full-screen viewer on that photo.

## 3. UI Test

- [ ] No overflow at 320 px; a long address truncates in the facts row and wraps in the address sheet.
- [ ] Loading shows skeleton cards; both themes read correctly.
