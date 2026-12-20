# Order details (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `GET tasks/{id}` + `history/` + `comments/` build the order; the cancel reason is the reason of the CANCELED history row.
- [ ] Cancel: `POST tasks/{id}/transition/` `{to_status: CANCELED, reason}`; a blank reason is refused (400 `reason_required`; the app cannot send one, its button is disabled); a started order is refused (403/409) and the error dialog shows.
- [ ] Another client's order id → 404 (no existence leak).
- [ ] Responsible people carry `phone`; a worker never receives colleagues' phones.

## 2. Mobile/Web Integration Test

- [ ] Yangi order: the title card with photos (three thumbnails and `+N`), the facts card (Holati, Manzil, Narxi, Sana), no responsible card, no chat button; the “⋯” menu offers Ulashish, Tahrirlash, Bekor qilish.
- [ ] Ulashish copies the order summary to the clipboard and shows a toast.
- [ ] Bekor qilish opens the reason sheet: with a blank reason the button is disabled; a valid reason spins the button, closes the sheet and the order turns “Bekor qilindi” with the red “Bekor qilish sababi” card.
- [ ] Jarayonda order: one responsible person shows name, phone and a call button (`tel:`); several show stacked avatars and open the list sheet; the “Chat” button opens the order chat; the menu offers only Ulashish.
- [ ] Bajarildi / Bekor qilindi (from the archive): facts and people only; no chat, no edit, no cancel.
- [ ] A cut-off or pinned Manzil row opens the address sheet; with a map pin it also offers “Xaritada ochish”.
- [ ] A photo opens the full-screen viewer on that photo.

## 3. UI Test

- [ ] No overflow at 320 px; a long address truncates in the facts row and wraps in the address sheet.
- [ ] Loading shows a plain spinner; both themes read correctly.
- [ ] “Manzil” row: an address that fits the line (and has no map pin) is plain text — no chevron, no sheet. A cut-off address, or one with a map pin, shows the chevron and a tap opens the address sheet, with NO press or hover effect.
- [ ] Order page: 12 px between the app bar and the first card; NO pull-to-refresh — dragging down does nothing when the page fits the screen; a long page still scrolls.
- [ ] Pressing a row of the “⋯” menu shows the ink (press/hover) effect on the row, then the menu closes and the action runs.
- [ ] Cancel sheet: an X at the top right closes it without canceling (inert while sending). The red button is disabled (gray, not pressable) while the reason is empty or only spaces, turns solid red as soon as text is typed and gray again when it is erased.
- [ ] “Chat” (in progress / in review) is pinned at the very bottom of the screen, 34 px above the edge, not under the last card; the cards scroll above it.
- [ ] While the order loads: a plain platform spinner in the middle of the page — no shimmer skeleton.
- [ ] Responsible person: the phone button shows a press/hover effect and opens the phone app with their number typed; where the device cannot call (simulator), the number is copied and a toast says so. No phone number → no button.
- [ ] Address sheet: title “Manzil” with an X at the right that closes it, then the whole address as plain text — no pin tile beside it.
- [ ] Several people: the “Mas’ul shaxslar” card shows an ink effect on press and opens the sheet. The sheet has an X at the top right; a list that fits does not scroll or bounce, a long one scrolls; each phone button shows a clear ink effect.
- [ ] A new client order is “Tekshiruvda”: no chat button, no responsible card; the “⋯” menu offers Ulashish, Tahrirlash, Bekor qilish. After the company confirms it, it is “Yangi” (still editable and cancellable); once a worker takes it, “Jarayonda” with the responsible card and the pinned Chat button. There is no result review: it ends “Bajarildi” or “Bekor qilindi”.
