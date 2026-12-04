# Settings tab (admin) — board 5.1, 5.10

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API test

### `CompanyRepository.getSettings` / `saveSettings` — GET and PATCH `legal/settings/`

- [ ] GET answers `auto_accept_orders` and `default_currency` (`USD` or `UZS`) to any signed-in person; PATCH changes them for the owner only (others 403).

## 2. Mobile/Web integration test

- [ ] “Foydalanuvchilar” opens the staff and client lists; “E’lon yuborish” opens the announcement form; “Biz haqimizda”, “Foydalanish shartlari” and “Maxfiylik siyosati” open their editors.
- [ ] The “Avtomatik qabul qilish” switch saves at once and goes back with an error toast when the server refuses. With it on, a client's new order is open (“Yangi”) without confirmation.
- [ ] “Valyuta” opens a two-item menu (`$`, so‘m) under the row; the pick is saved and becomes the currency a new task starts with.

## 3. UI test

- [ ] Large “Sozlamalar” title and three cards under small captions (Foydalanuvchilar, Ish jarayoni, Kompaniya); a short page does not scroll; the last card clears the floating tab bar.
- [ ] Account actions that used to live here (appearance, login and password, language, sign-out) are in the side menu.

## 4. Logical/Business test

- [ ] The appearance sheet reads and writes the app-wide `SettingsRepository`; there is no bloc for it.
