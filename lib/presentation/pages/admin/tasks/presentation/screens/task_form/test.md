# Task form (admin) — boards 6.1–6.5, 2.7

A plan for an AI to execute against; nothing here is run unless the user asks.

- [ ] One page: client, title, description, photos, address, date and time, employees, price with so‘m/$; “Yaratish” or “Saqlash”.
- [ ] Title and date are required; client, employees, address and price are optional.
- [ ] Client picker is single choice with search and “Yangi mijoz qo‘shish”; staff picker lists workers only, multiple, selection survives a new search.
- [ ] Create sends `client`, `client_name`, `worker_ids`; edit keeps the priority and updates the assignees.
- [ ] The “Saqlash”/“Yaratish” button sits in a bar pinned 34 px above the bottom with a hairline on top; the fields scroll above it. The address field has a pin button (toast “Xaritadan belgilash tez orada qo‘shiladi”); the photo tile is dashed and opens the gallery only (several photos at once).
- [ ] Board 2.7: 12 px labels, 14 px values; client, date and employees are 48 px rows with a glyph (employees: up to two avatars and “Sardor K., Murod Y.”) and a chevron; the photos come first and the dashed camera tile last; each photo has a remove button.
