# Home page order list (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `GET tasks?status=fresh,prog,rev&sort=created` (backend `ordering=-created_at`) (its own `MainOrdersBloc`); page 1 is ONE request; the next page only near the end.
- [ ] The list answer is SLIM: for a client each row carries only `id, number, title, status, due_date, due_time, agreed_value, currency, address, created_at` (no description, people, priority, creator, coordinates, attachments); the full order comes from the detail request when a card is opened.
- [ ] Auth error: expired token → 401 → session cleared and sign-in shown.
- [ ] Cached-first: reopening shows the cached cards at once, then the fresh page replaces them; a failed refresh keeps the cache and shows the error dialog.
- [ ] A client only receives their own orders.

## 2. Mobile/Web Integration Test

- [ ] Loading shows three shimmering card skeletons (code and pill line, title line, address and date lines, hairline with the price row — the frame of a card); the header (avatar, name, buttons) never shimmers — it is already known.
- [ ] No active order (no pull-to-refresh in this state): a round tile, “Hozircha faol buyurtma yo‘q”, “Birinchi buyurtmangizni hoziroq bering” and the outlined “Buyurtma berish” button under the text; with orders there is NO button under the cards (the header “+” places an order) and the last card clears the system bar.
- [ ] A failed first load draws the error state of its kind (no connection, timeout, 404, 401, 403, 429, 500 or unknown); the retry button reloads; no dialog opens on top of it.
- [ ] A 401 failure shows the “Sessiya tugadi” state whose “Qayta kirish” button clears the tokens, the stored account and all cached data and opens the sign-in screen; after signing in as another client no cached order of the previous one appears.
- [ ] Pull-to-refresh keeps the old cards on screen (with the refresh indicator) and swaps them for the fresh page when it arrives; a tap on a card opens the order.

## 3. UI Test

- [ ] No overflow at 320 px; both themes read correctly.
- [ ] Spacing, loading and loaded alike: 12 px from the app bar to the first card, 12 px between cards, 24 px under the last card (on Android above the system navigation bar).
- [ ] Newest first: an order just placed with “+” is the FIRST card when the form closes, whatever its date; it needs no confirmation to appear, and the toast says only “Buyurtma yuborildi”.
- [ ] Cancel an order (also when it was opened from a notification), then go back home: the card is already gone, with no skeleton or spinner, and the order is in the history under “Bekor qilingan”. Editing an order updates its card the same way.
