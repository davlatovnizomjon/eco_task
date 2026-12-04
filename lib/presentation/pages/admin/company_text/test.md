# Company texts editor (admin) — boards 5.11–5.13

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API test

### `CompanyRepository.getText` / `saveText` — GET `legal/<kind>/`, PUT `legal/<kind>/edit/`

- [ ] `kind` = `about`, `terms` or `privacy`. GET answers the published Uzbek text (404 reads as empty); PUT `{title, message, instagram}` (the last two only for `about`) answers the saved text. The owner only (others 403); a blank `message` is 400.

## 2. Mobile/Web integration test

- [ ] The editor loads the published text into the fields; “Saqlash” publishes it, shows “O‘zgarishlar saqlandi” and closes. Clients see the new About page and both legal pages.

## 3. UI test

- [ ] “Biz haqimizda”: headline, text and the Instagram link with its hint; “Foydalanish shartlari” and “Maxfiylik siyosati”: one tall text field and the hint “Mijozlar va xodimlar shu matnni ko‘radi.”; “Saqlash” pinned 34 px above the bottom, gray while the text is empty. A spinner while loading and a retry state on a failure.

## 4. Logical/Business test

- [ ] The About picture field of board 5.11 is not editable yet (the page keeps its current picture).
