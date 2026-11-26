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
- [ ] Bekor qilish sabab oynasini ochadi: bo‘sh sabab maydonni qizartiradi; to‘g‘ri sabab tugmani aylantiradi, oyna yopiladi va buyurtma “Bekor qilindi” bo‘lib qizil “Bekor qilish sababi” kartasi chiqadi.
- [ ] Jarayonda: bitta mas’ul — ism, telefon va qo‘ng‘iroq tugmasi; bir nechta — qatorlashgan avatarlar va ro‘yxat oynasi; “Chat” tugmasi buyurtma chatini ochadi; menyuda faqat Ulashish.
- [ ] Bajarildi / Bekor qilindi (arxivdan): faqat faktlar va odamlar; chat, tahrirlash, bekor qilish yo‘q.
- [ ] Manzil qatori manzil oynasini ochadi; xarita nuqtasi bo‘lsa “Xaritada ochish” ham bor.
- [ ] Rasm to‘liq ekranda ochiladi.

## 3. UI testi

- [ ] 320 px da toshmaydi; uzun manzil faktlar qatorida qisqaradi, manzil oynasida o‘raladi.
- [ ] Yuklanayotganda skelet kartalar; ikkala mavzu to‘g‘ri.
