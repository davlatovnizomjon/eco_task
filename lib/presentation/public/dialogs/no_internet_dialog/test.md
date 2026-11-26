# No internet dialog — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] “Qayta urinish” sends a real request (`GET support/`); ANY answer from the server (even 404 or 500) counts as “online”, only a failed connection counts as “offline”.

## 2. Mobile/Web Integration Test

- [ ] With the network off the dialog opens over the screen that failed; tapping outside it and the back button do NOT close it.
- [ ] “Qayta urinish” while still offline: the button shows only a spinner (no text) briefly, the dialog stays and its text says “Hali ulanish yo‘q…”.
- [ ] “Qayta urinish” after the network is back: the dialog closes and the screen reloads (on the client home page the unread counter and the order list are requested again).
- [ ] Several requests failing together open ONE dialog, not a stack.
- [ ] The “no internet” failure is never drawn as an error state; the page behind the dialog is empty.

## 3. UI Test

- [ ] Card 326 px wide, 20 px corners, 56 px amber tile with the no-wifi glyph, headline 18 px, hint 15 px, one green 46 px button with the refresh glyph; the screen behind is dimmed.
- [ ] Both themes read correctly; no overflow at 320 px.
