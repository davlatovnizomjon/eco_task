# Announcement form (admin) — board 5.9

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API test

### `CompanyRepository.announce` — POST `notifications/announce/`

- [ ] `{audience: all|workers|managers|clients, title, body}` answers `{recipients: N}`; each person gets a `promo` notification (and a push) with the title and body. The owner only (others 403); an unknown audience is 400.

## 2. Mobile/Web integration test

- [ ] “Yuborish” sends, shows the toast “E’lon yuborildi: N kishi” and closes; the recipients see it in their notification list.

## 3. UI test

- [ ] “Kimga” pills (Hammaga, Xodimlarga, Menejerlarga, Mijozlarga) with one selected, the title field, the text field and “Yuborish” pinned 34 px above the bottom; the button is gray until both fields hold text and spins while sending.

## 4. Logical/Business test

- [ ] The sender does not receive their own announcement; inactive accounts get none.
