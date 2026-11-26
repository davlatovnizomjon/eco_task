# Mijoz bosh sahifasi (menyu, sarlavha, dispetcher) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] Bosh sahifa ochilganda UCHTA narsani yuklaydi: buyurtmalar ro‘yxati (`GET tasks?...`), profil (`GET account`, backendda `auth/me/`) va o‘qilmaganlar soni (`GET notifications/unread-count/`, faqat son) — menyudagi “Bildirishnomalar” qatorining qizil nishonchasini to‘ldiradi; oxirgi ikkitasidagi xato jim o‘tadi (dialog faqat “internet yo‘q” holatida).
- [ ] Dispetcher kontaktlari: `GET support/` (umumiy `public/dialogs/dispatcher_sheet`, o‘z bloc i) FAQAT quloqchin tugmasi bosilganda va FAQAT kontaktlar hali noma’lum bo‘lganda yuboriladi (bosh sahifa ochilganda emas): birinchi ochilishda shimmer skelet (kamida 0,6 s), so‘ng kontaktlar; keyingi ochilishlarda darhol ko‘rinadi, so‘rov YO‘Q; 404 — “e’lon qilinmagan” matni, xato emas.
- [ ] Chiqish: `POST auth/logout/` tokenni bekor qiladi; so‘rov muvaffaqiyatsiz bo‘lsa ham mahalliy sessiya tozalanadi.

## 2. Mobil/Web integratsiya testi

- [ ] Bosh sahifa dialogni FAQAT “internet yo‘q” holatida ochadi (yopilmaydigan “Internet yo‘q” dialogi); o‘qilmaganlar soni yoki buyurtmalar ro‘yxatining 401, 403, 404, 429, 500, vaqt tugashi yoki boshqa xatosi dialog ochmaydi (ro‘yxat o‘zining xato holatini ko‘rsatadi).
- [ ] `client` / `client` bilan kiring: sarlavhada avatar, “Xayrli kun,” va ism; faol buyurtmalar ro‘yxati va “Buyurtma berish” tugmasi ko‘rinadi.
- [ ] Faol buyurtma yo‘q bo‘lsa “Hozircha faol buyurtma yo‘q”; yuklanayotganda beshta skelet karta.
- [ ] Quloqchin belgisi dispetcher oynasini ochadi (xato holati: qizil belgi, “Ma’lumot yuklanmadi” va HAR QANDAY xatoda — internet, server, vaqt tugashi — “Qayta urinish” tugmasi; sarlavhada ish vaqti qatori yo‘q): ish vaqti, qo‘ng‘iroq qatori (`tel:`) va Telegram qatori; yuklanayotganda ikki skelet qator.
- [ ] Avatar va burger chap menyuni ochadi: Profil, Arxiv, Bildirishnomalar (qizil nishoncha), Maxfiylik siyosati (brauzerda veb-sahifa), Biz haqimizda va pastda Chiqish.
- [ ] Menyu qatorlari (Profil, Arxiv, Bildirishnomalar, Biz haqimizda) ekranini menyuni YOPMASDAN ochadi: menyu ochilgan ekran ortida ochiq turadi va Orqaga bosilgach ham ochiq; Maxfiylik siyosati ham shunday; chiqish savoli ochiq menyu ustida chiqadi.
- [ ] Menyu ko‘rinishi: o‘ng cheti yumaloq (24 px), yumshoq soya; sarlavhada 64 px avatar, ism (18 px qalin) va telefon; qatorlar 56 px, 36 px rangli belgi, sarlavha, ixtiyoriy kulrang qiymat / qizil nishoncha va chevron; “Chiqish” (qizil, qalin, chevronsiz) chiziq ostida pastda turadi.
- [ ] “Til” qatorida “O‘zbekcha” ko‘rinadi; bosilsa qator ostida “Ilova tili” oynasi (200 px) chiqadi: O‘zbekcha (bayroq, rangli, belgi), Ўзбекча va Русский; tashqarini yoki istalgan tilni bosish yopadi — ilova faqat o‘zbekcha, shuning uchun hech narsa o‘zgarmaydi.
- [ ] Chiqish “Hisobdan chiqasizmi?” deb so‘raydi; tasdiqlansa kirish ekraniga qaytadi; “Bekor qilish” sessiyani saqlaydi.

## 3. UI testi

- [ ] 320 px da toshib ketmaydi; uzun ism sarlavha va menyuda ko‘p nuqta bilan qisqaradi.
- [ ] Och va to‘q mavzuda to‘g‘ri o‘qiladi; menyu qatorlari 56 px balandlikda.
- [ ] Sarlavha va menyu tugmalarida ekran o‘qigich yorliqlari bor.
