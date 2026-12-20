# Chat (admin) — boards 3.1–3.10

A plan for an AI to execute against; nothing here is run unless the user asks.

- [ ] The chat tab opens the one general room above the shell; Back returns; the tab badge is that room’s unread count.
- [ ] `POST conversations {kind: GENERAL}` returns the same room for every staff account; clients get 403.
- [ ] Search: `GET messages?q=`; files: `GET messages?media=1` (newest 100).
- [ ] Task chats still open from the task details.
