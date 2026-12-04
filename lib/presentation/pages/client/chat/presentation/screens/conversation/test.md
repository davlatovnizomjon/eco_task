# Order chat (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `GET conversations/` for the order's chat, REST history, and the live socket `/ws/chat/<id>/`; a send falls back to REST when the socket is down.
- [ ] A client reaches only the chat of their own order.

## 2. Mobile/Web Integration Test

- [ ] Order page → Chat (Jarayonda orders only): the bar shows only the back arrow, “Chat” and the order code — no avatars of the responsible people (they are on the order page).
- [ ] Sending a message shows it on the right at once (optimistic) with a tick; a reply from staff appears on the left with the author's name.
- [ ] The paperclip adds photos; the send button is active only with text.
- [ ] Empty chat shows “Hozircha xabar yo‘q”; while loading, skeleton rows; offline shows the warning line above the bar.

## 3. UI Test

- [ ] No overflow at 320 px with the keyboard open; both themes read correctly.
- [ ] Opening the chat shows the shimmer of board 6.7 (a day caption and six bubbles at the bottom, mine right, others left; the header and input bar are already there) and no orange “Aloqa uzildi” line while the first connection opens; that line appears only when the link really drops.
- [ ] Input bar: the upright paperclip, the field and the round send button (plane pointing right, centred) share one height and sit on one line.
