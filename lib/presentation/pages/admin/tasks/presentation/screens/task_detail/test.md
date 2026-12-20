# Task details (admin) — boards 2.6–2.15

A plan for an AI to execute against; nothing here is run unless the user asks.

- [ ] Head (title, description, photos with viewer), facts (status, address sheet, date, price), client card with call, team card with the “Jamoa” sheet.
- [ ] Open tasks have the “⋯” menu (edit, share, cancel with a required reason) and the chat button; done and canceled tasks have neither.
- [ ] No assignees → dashed card and “Xodim biriktirish” (form opens with the staff sheet). In review → “Tasdiqlash” completes the task.
- [ ] A finished task with figures shows “Hisob-kitob”: agreed price, paid, expense, profit = paid − expense. Canceled shows the reason card.
- [ ] The client phone is sent to staff only (`client_phone`).
- [ ] A client order “Tekshiruvda”: only the “Tasdiqlash” button (no chat, no assign card, no team); confirming (`POST tasks/{id}/transition/` `{to_status: OPEN}`) makes it “Yangi”. The “⋯” menu still cancels it. The list filter has a “Tekshiruvda” group. There is no result approval any more.
- [ ] The buttons (chat + “Tahrirlash”/“Xodim biriktirish”, or “Tasdiqlash”) are pinned 34 px above the bottom; the page has no pull-to-refresh and loads with a spinner. The cancel sheet has a close X and its red button stays disabled until a reason is typed. The address sheet (X, bordered card with pin tile, “Xaritada ochish” always; without a pin it searches the address) and the “Jamoa” sheet (X, hairlines, tappable phone, call button with a copy-to-clipboard fallback) follow boards 2.8, 2.13 and 2.14. The photo viewer is the one shared `PhotoViewer` (board 2.15): round X, swipeable photo, thumbnail strip with the shown one ringed; it looks the same in every section.
