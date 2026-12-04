# Report download sheet (admin) — board 4.3

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API test

### `ReportsRepository.downloadFile` — GET `reports/export-file/?kind=`

- [ ] `kind` = `staff`, `clients`, `finance`, `tasks` or `all` answers 200 with an Excel file (`PK` zip header, `spreadsheetml.sheet`); `all` holds the four as sheets. Another kind gives 400.
- [ ] A worker gets 403; `finance` and `all` also need finance access.

## 2. Mobile/Web integration test

- [ ] A row downloads its file with the row's spinner, then the phone's share sheet opens with the `.xlsx` (save to files, send). Only one download runs at a time. A failure shows the error toast.

## 3. UI test

- [ ] Title with a close X, the note “Har biri butun davr uchun alohida Excel fayl…”, four rows (tile, title, hint, download glyph) in one bordered card and the “Hammasini yuklab olish” button.

## 4. Logical/business test

- [ ] The sheets hold staff (name, phone, role), clients (name, phone, address), finished tasks with price, paid, expense and profit, and every task with status, price, date, team and client.
