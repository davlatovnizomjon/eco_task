# Mijoz bosh sahifasi (menyu, sarlavha) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] Bosh sahifa ochilganda UCHTA narsani yuklaydi: buyurtmalar ro‘yxati (`GET tasks?...`), profil (`GET account`, backendda `auth/me/`) va o‘qilmaganlar soni (`GET notifications/unread-count/`, faqat son) — menyudagi “Bildirishnomalar” qatorining qizil nishonchasini to‘ldiradi; oxirgi ikkitasidagi xato jim o‘tadi (dialog faqat “internet yo‘q” holatida).
- [ ] Chiqish: `POST auth/logout/` tokenni bekor qiladi; so‘rov muvaffaqiyatsiz bo‘lsa ham mahalliy sessiya tozalanadi.

## 2. Mobil/Web integratsiya testi

- [ ] Bosh sahifa dialogni FAQAT “internet yo‘q” holatida ochadi (yopilmaydigan “Internet yo‘q” dialogi); o‘qilmaganlar soni yoki buyurtmalar ro‘yxatining 401, 403, 404, 429, 500, vaqt tugashi yoki boshqa xatosi dialog ochmaydi (ro‘yxat o‘zining xato holatini ko‘rsatadi).
- [ ] `client` / `client` bilan kiring: sarlavhada avatar, “Xayrli kun,”, ism, “+” va menyu tugmasi; faol buyurtmalar ro‘yxati ko‘rinadi, ostida tugma yo‘q.
- [ ] Faol buyurtma yo‘q bo‘lsa “Hozircha faol buyurtma yo‘q”; yuklanayotganda uchta skelet karta.
- [ ] Sarlavhadagi “+” bir sahifali buyurtma formasini ochadi; faol buyurtma bor yoki yo‘qligidan qat’i nazar ishlaydi. Bosh sahifa sarlavhasida dispetcher tugmasi yo‘q; dispetcher menyu qatorida.
- [ ] Burger chap menyuni ochadi (sarlavhadagi avatarni bosish hech narsa qilmaydi): Profilni tahrirlash, Buyurtmalar tarixi, Bildirishnomalar (qizil nishoncha), Dispetcher, Maxfiylik siyosati (brauzerda veb-sahifa), Biz haqimizda va pastda Chiqish.
- [ ] Menyu qatorlari (Profil, Arxiv, Bildirishnomalar, Biz haqimizda) ekranini menyuni YOPMASDAN ochadi: menyu ochilgan ekran ortida ochiq turadi va Orqaga bosilgach ham ochiq; Maxfiylik siyosati ham shunday; chiqish savoli ochiq menyu ustida chiqadi.
- [ ] Menyu ko‘rinishi: o‘ng cheti yumaloq (24 px), yumshoq soya; sarlavhada 64 px avatar, ism (18 px qalin) va telefon; qatorlar 56 px, 36 px rangli belgi, sarlavha, ixtiyoriy kulrang qiymat / qizil nishoncha va chevron; “Chiqish” (qizil, qalin, chevronsiz) chiziq ostida pastda turadi.
- [ ] Menyuda “Til” qatori bor (globus belgisi, joriy til nomi, strelka): “Dispetcher” va “Maxfiylik siyosati” orasida; bosilganda til varaqasi ochiladi (O‘zbekcha / Русский / English, radio belgilari). Til tanlansa butun ilova bir zumda qayta chiziladi (kalit yetishmay qolmaydi), varaqa yopiladi va qayta ishga tushirgandan keyin ham saqlanadi.
- [ ] Chiqish “Hisobdan chiqasizmi?” deb so‘raydi; tasdiqlansa kirish ekraniga qaytadi; “Bekor qilish” sessiyani saqlaydi.

## 3. UI testi

- [ ] 320 px da toshib ketmaydi; uzun ism sarlavha va menyuda ko‘p nuqta bilan qisqaradi.
- [ ] Och va to‘q mavzuda to‘g‘ri o‘qiladi; menyu qatorlari 56 px balandlikda.
- [ ] Sarlavha va menyu tugmalarida ekran o‘qigich yorliqlari bor (`Buyurtma berish`, `Menyuni ochish`).
- [ ] Sarlavhadagi “+” va menyu tugmalari bosilganda dumaloq splash, sichqoncha ustiga kelganda highlight ko‘rsatadi.
- [ ] Ismi kiritilmagan mijoz (ro‘yxat bo‘sh bo‘lsa ham, to‘la bo‘lsa ham) sarlavha va menyuda login emas, “Mijoz” va odam belgili avatar bilan ko‘rinadi; profil formasida ism maydoni bo‘sh, rasm yuklash ism saqlamaydi.
- [ ] Buyurtma formasidan qaytilganda (sarlavhadagi “+” yoki bo‘sh holat tugmasi) ro‘yxat qayta yuklanadi: bo‘sh ro‘yxatda tortib yangilash bo‘lmasa ham birinchi buyurtma ko‘rinadi.
- [ ] Dialogda “Chiqish” bosilganda qizil tugmada faqat spinner aylanadi, “Bekor qilish” oq fon va qora yozuvida qoladi (kulrang bo‘lmaydi), ikkalasi ham bosilmaydi va dialog yopilmaydi.
- [ ] Menyu → Dispetcher (quloqchin, ko‘k belgi) ochiq menyu ustida dispetcher oynasini ochadi: `GET support/` faqat shu paytda ketadi (birinchi ochilishda skelet, keyin keshdan); oynada qo‘ng‘iroq (`tel:`) va Telegram (`t.me`); xato bo‘lsa oynaning o‘zida qayta urinish holati.
