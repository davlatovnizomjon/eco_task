# Order card (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] The card is a pure widget (no request); the lists that use it are covered by `main/.../main_orders` and `archive`, the order page by `task_detail`, the form by `task_form`.

## 2. Mobile/Web Integration Test

- [ ] Card (public `TaskCard`, identical for every role): colored left edge, the code (`ECO-2042`), the status pill, a ONE-line title, the full address on one line (ends in “…”), the date and, under a hairline, “Narxi” with the price, or a gray “Kelishilmagan” when none is agreed; the row is absent only when the person may not see money (the server sends no `agreed_value`).
- [ ] Accent and pill colors: Yangi gray, Jarayonda blue, Bajarildi green, Bekor qilindi red.

## 3. UI Test

- [ ] A very long title is cut after two lines with an ellipsis; no overflow at 320 px; both themes read correctly; the skeleton has the same frame as a card, price row included.
