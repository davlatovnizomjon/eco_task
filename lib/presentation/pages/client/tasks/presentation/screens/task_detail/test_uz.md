# Buyurtma tafsiloti (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] `GET tasks/{id}` + `history/` + `comments/` buyurtmani yig‘adi; bekor qilish sababi CANCELED tarix qatoridagi sabab.
- [ ] Bekor qilish: `POST tasks/{id}/transition/` `{to_status: CANCELED, reason}`; bo‘sh sabab 400 (`reason_required`) bilan rad etiladi; boshlangan buyurtma 403/409.
- [ ] Boshqa mijozning buyurtma id si → 404.
- [ ] Mas’ullarda `phone` bor; ishchiga hamkasblarning telefoni berilmaydi.

## 2. Mobil/Web integratsiya testi

- [ ] Yangi buyurtma: sarlavha kartasi rasmlar bilan (uchta kichik rasm va `+N`), faktlar kartasi (Holati, Manzil, Narxi, Sana), mas’ul kartasi va chat tugmasi yo‘q; “⋯” menyusida Ulashish, Tahrirlash, Bekor qilish.
- [ ] Ulashish buyurtma xulosasini buferga nusxalaydi va xabar ko‘rsatadi.
- [ ] Bekor qilish sabab oynasini ochadi: sabab bo‘sh bo‘lsa tugma o‘chiq; to‘g‘ri sabab tugmani aylantiradi, oyna yopiladi va buyurtma “Bekor qilindi” bo‘lib qizil “Bekor qilish sababi” kartasi chiqadi.
- [ ] Jarayonda: bitta mas’ul — ism, telefon va qo‘ng‘iroq tugmasi; bir nechta — qatorlashgan avatarlar va ro‘yxat oynasi; “Chat” tugmasi buyurtma chatini ochadi; menyuda faqat Ulashish.
- [ ] Bajarildi / Bekor qilindi (arxivdan): faqat faktlar va odamlar; chat, tahrirlash, bekor qilish yo‘q.
- [ ] Qirqilgan yoki xaritada belgilangan Manzil qatori manzil oynasini ochadi; xarita nuqtasi bo‘lsa “Xaritada ochish” ham bor.
- [ ] Rasm to‘liq ekranda ochiladi.

## 3. UI testi

- [ ] 320 px da toshmaydi; uzun manzil faktlar qatorida qisqaradi, manzil oynasida o‘raladi.
- [ ] Yuklanayotganda oddiy spinner; ikkala mavzu to‘g‘ri.
- [ ] “Manzil” qatori: qatorga sig‘adigan (va xaritada belgilanmagan) manzil oddiy matn — strelka ham, oyna ham yo‘q. Qirqilib qolgan yoki xaritada belgisi bor manzilda strelka bo‘ladi va bosilsa manzil oynasi ochiladi, bosilish yoki hover effekti YO‘Q.
- [ ] Buyurtma sahifasi: app bar va birinchi kartochka orasida 12 px; pastga tortib yangilash YO‘Q — sahifa ekranga sig‘sa umuman qimirlamaydi; uzun sahifa skroll bo‘ladi.
- [ ] “⋯” menyusidagi qator bosilganda qatorda inkwell (bosilish/hover) effekti chiqadi, keyin menyu yopilib amal bajariladi.
- [ ] Bekor qilish oynasi: o‘ng tepada X bekor qilmasdan yopadi (yuborilayotganda ishlamaydi). Sabab bo‘sh yoki faqat bo‘shliq bo‘lsa qizil tugma o‘chiq (kulrang, bosilmaydi), matn yozilishi bilan to‘liq qizil bo‘ladi, o‘chirilsa yana kulrang.
- [ ] “Chat” tugmasi (jarayonda / tekshiruvda) oxirgi kartochka ostida emas, ekranning eng pastida, chetdan 34 px tepada mahkamlangan; kartochkalar uning ustida skroll bo‘ladi.
- [ ] Buyurtma yuklanayotganda: sahifa o‘rtasida oddiy platforma spinneri — shimmer skelet yo‘q.
- [ ] Mas’ul shaxs: telefon tugmasida bosilish/hover effekti bor va u raqami yozilgan holda telefon ilovasini ochadi; qurilma qo‘ng‘iroq qila olmasa (simulyator) raqam nusxalanadi va toast chiqadi. Raqam yo‘q bo‘lsa tugma yo‘q.
- [ ] Manzil oynasi: “Manzil” sarlavhasi va o‘ngda yopadigan X, ostida butun manzil oddiy matn — yonida pin ikonkasi yo‘q.
- [ ] Bir nechta odam: “Mas’ul shaxslar” kartochkasi bosilganda inkwell effekti chiqadi va oyna ochiladi. Oynaning o‘ng tepasida X bor; sig‘adigan ro‘yxat skroll bo‘lmaydi va sakramaydi, uzuni skroll bo‘ladi; har bir telefon tugmasida aniq inkwell effekti chiqadi.
- [ ] Mijozning yangi buyurtmasi “Tekshiruvda”: chat tugmasi ham, mas’ul kartasi ham yo‘q; “⋯” menyusida Ulashish, Tahrirlash, Bekor qilish. Kompaniya tasdiqlagach “Yangi” bo‘ladi (hali tahrirlash va bekor qilish mumkin); xodim olgach “Jarayonda” — mas’ul kartasi va pastdagi Chat tugmasi chiqadi. Natijani tekshirish yo‘q: “Bajarildi” yoki “Bekor qilindi” bilan tugaydi.
