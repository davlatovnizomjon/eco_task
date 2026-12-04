# Boshqaruv paneli (admin bosh sahifasi)

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] `GET reports/dashboard/` `total`, `in_progress`, `completed`, `canceled`, `week_total`, `week_percent`, `week_delta`, `pending_new`, `pending_client` qaytaradi; mock va live bir xil modelga o‘qiladi.
- [ ] Qo‘shimcha so‘rovlar: `GET tasks?who=<men>&status=new,prog` (o‘z vazifalarim), xodim va mijozlar soni uchun `GET users`.
- [ ] 401 → kirish oynasi; birinchi yuklash xatosida qayta urinish holati; yangilash xatosida keshdagi raqamlar qoladi.

## 2. Mobil/Web integratsiya testi

- [ ] Avatar yon menyuni, qo‘ng‘iroqcha bildirishnomalarni ochadi.
- [ ] Samaradorlik kartochkasi Hisobot bo‘limini; to‘rtta hisoblagich va tasdiq qatorlari Vazifalar bo‘limini ochadi.
- [ ] Tezkor amallar yangi vazifa, xodimlar va mijozlar ekranlarini ochadi.
- [ ] Vazifalar to‘plamini surish kartalarni almashtiradi; tortib yangilash qayta yuklaydi. Old karta — umumiy `TaskCard`.

## 3. UI testi

- [ ] Canvas’dagi 1.1–1.6 ekranlar, yorug‘ va qorong‘i, 320 px da toshmaydi.
- [ ] O‘z vazifasi yo‘q → blok umuman ko‘rinmaydi. Vazifa yo‘q → 0%, “Hali vazifa yo‘q”, kulrang nollar.
- [ ] Tasdiq kutayotgan yo‘q → “Hammasi joyida”. Yuklanishda shimmer.

## 4. Mantiqiy test

- [ ] Haftalik ulush = bajarilgan / shu hafta muddati kelgan vazifalar (bekor qilinganlar hisobga olinmaydi); farq belgisi o‘tgan hafta bilan solishtiradi, solishtirishga narsa bo‘lmasa yashiriladi.
- [ ] Yuklanayotganda: sahifa shaklini saqlaydi (sarlavha, nomlar, katak izohlari haqiqiy), faqat qiymatlar shimmer bo‘ladi: samaradorlik halqasi bo‘sh va chiziqlari shimmer, har bir hisoblagich, xodim/mijoz soni va ikki tasdiq qatori shimmer bloklar; hozircha pastga tortib yangilash yo‘q.
