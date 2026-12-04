# Bildirishnomalar (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] `GET notifications/` (sahifalangan) va `POST notifications/read/`; `task.created`, `task.confirmed`, `profile.verified` turlari uchta yozuvga mos.
- [ ] Auth xatosi → 401 → kirish; yuklash xatosida qayta urinish holati.

## 2. Mobil/Web integratsiya testi

- [ ] Menyu → Bildirishnomalar: yozuvlarda belgi, sarlavha va vaqt, matn va o‘qilmagan nuqta; tekshiruv tugmasi hammasini o‘qilgan qiladi va menyu nishonchasi 0 bo‘ladi.
- [ ] Buyurtma yaratilsa “Buyurtma yaratildi”; xodim tasdiqlasa “Buyurtma tasdiqlandi”; profil tasdiqlansa “Profil tasdiqlandi” qo‘shiladi.
- [ ] Bo‘sh ro‘yxatda “Hozircha xabar yo‘q”.

## 3. UI testi

- [ ] 320 px da toshmaydi; ikkala mavzu to‘g‘ri.

## 4. Yangi dizayn

- [ ] Har bir bildirishnoma alohida kartochka; o‘qilmagani och yashil fonda va nuqta bilan.
- [ ] Buyurtma bildirishnomasi ochilganda o‘sha buyurtma kartochkasi ko‘rinadi (yuklanmasa, kartochkasiz); “Buyurtmaga o‘tish” buyurtmani ochadi.
- [ ] 3.1 taxta: ikonkasiz, to‘liq enli tekis qatorlar; o‘qilmaganlari och yashil fonda, 10 px yashil nuqta va qalin sarlavha bilan; vaqt bugun `15:10`, “Kecha”, aks holda `20-noyabr`; matn ko‘pi bilan ikki qator; oxirgi qatorda chiziq yo‘q.
- [ ] 3.2–3.6 taxtalar: oynada chapda sarlavha va ostida “Bugun, 15:10”, o‘ngda yopish (X) tugmasi, chapga tekislangan to‘liq matn va bitta keng tugma: buyurtma yozuvlarida “Buyurtmaga o‘tish”, reklama va “profil tasdiqlandi”da “Buyurtma berish”, yangi versiyada “Yangilash” (`GET app-version/` dagi do‘kon havolasini ochadi; havola yo‘q yoki ochilmasa xato toasti). Boshqa yozuvlarda tugma yo‘q. Buyurtma kartasi yo‘q. X, pastga surish yoki tashqariga bosish yopadi.
- [ ] 3.7 taxta: qo‘ng‘iroq belgisi, “Bildirishnomalar yo‘q” va izohi; “hammasi o‘qildi” tugmasi va tortib yangilash yo‘q.
- [ ] Buyurtma holati bajarildiga o‘tsa “Buyurtma bajarildi”, bekor yoki bajarilmagan bo‘lsa “Buyurtma bekor qilindi”. Reklama (`promo`) va yangi versiya (`app.update`) yozuvlari sarlavha va `body` matnini `GET notifications/` dan oladi; ularni yuboradigan oyna hali yo‘q.
- [ ] O‘qilmagan yozuv ochilganda (yoki “hammasi o‘qildi”) loading CHIQMAYDI va hech narsa qayta yuklanmaydi: oyna darhol ochiladi, `POST notifications/read/` orqa fonda ketadi va muvaffaqiyatda faqat o‘sha qatorlarning fon rangi va nuqtasi yo‘qoladi, menyudagi nishoncha kamayadi. Xato bo‘lsa o‘qilmagan qoladi va xato toasti chiqadi. O‘qilgan yozuvni ochish so‘rov yubormaydi.
