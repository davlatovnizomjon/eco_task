# Sozlamalar tabi (admin) — taxtalar 5.1, 5.10

Sun’iy intellekt bajarishi uchun reja; foydalanuvchi so‘ramaguncha hech narsa ishga tushirilmaydi.

## 1. API test

### `CompanyRepository.getSettings` / `saveSettings` — GET va PATCH `legal/settings/`

- [ ] GET har qanday kirgan odamga `auto_accept_orders` va `default_currency` (`USD` yoki `UZS`) ni beradi; PATCH faqat egaga ruxsat (boshqalarga 403).

## 2. Mobil/Web integratsiya testi

- [ ] “Foydalanuvchilar” xodimlar va mijozlar ro‘yxatini ochadi; “E’lon yuborish” e’lon formasini; “Biz haqimizda”, “Foydalanish shartlari” va “Maxfiylik siyosati” o‘z tahrirlagichlarini ochadi.
- [ ] “Avtomatik qabul qilish” tugmasi darrov saqlanadi, server rad etsa xato toasti bilan orqaga qaytadi. Yoqilgan bo‘lsa, mijozning yangi buyurtmasi tasdiqsiz ochiq (“Yangi”) bo‘ladi.
- [ ] “Valyuta” qator ostida ikki bandli menyu ochadi (`$`, so‘m); tanlov saqlanadi va yangi vazifa shu valyutada boshlanadi.

## 3. UI test

- [ ] Katta “Sozlamalar” sarlavhasi va kichik yozuvlar ostida uchta karta (Foydalanuvchilar, Ish jarayoni, Kompaniya); qisqa sahifa aylanmaydi; oxirgi karta suzuvchi tab panelidan yuqorida.
- [ ] Bu yerda turgan hisob amallari (ko‘rinish, login va parol, til, chiqish) yon menyuga ko‘chirilgan.

## 4. Mantiqiy/biznes test

- [ ] Ko‘rinish varaqasi umumiy `SettingsRepository`ni o‘qiydi va yozadi; uning blok yo‘q.
