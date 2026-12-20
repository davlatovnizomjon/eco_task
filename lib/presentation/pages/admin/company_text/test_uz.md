# Kompaniya matnlari tahrirlagichi (admin) — taxtalar 5.11–5.13

Sun’iy intellekt bajarishi uchun reja; foydalanuvchi so‘ramaguncha hech narsa ishga tushirilmaydi.

## 1. API test

### `CompanyRepository.getText` / `saveText` — GET `legal/<kind>/`, PUT `legal/<kind>/edit/`

- [ ] `kind` = `about`, `terms` yoki `privacy`. GET e’lon qilingan o‘zbekcha matnni beradi (404 bo‘sh deb o‘qiladi); PUT `{title, message, instagram}` (oxirgi ikkitasi faqat `about` uchun) saqlangan matnni qaytaradi. Faqat ega (boshqalarga 403); bo‘sh `message` 400.

## 2. Mobil/Web integratsiya testi

- [ ] Tahrirlagich e’lon qilingan matnni maydonlarga yuklaydi; “Saqlash” uni e’lon qiladi, “O‘zgarishlar saqlandi” ni ko‘rsatadi va yopiladi. Mijozlar yangi “Biz haqimizda” va ikkala huquqiy sahifani ko‘radi.

## 3. UI test

- [ ] “Biz haqimizda”: sarlavha, matn va izohli Instagram havolasi; “Foydalanish shartlari” va “Maxfiylik siyosati”: bitta uzun matn maydoni va “Mijozlar va xodimlar shu matnni ko‘radi.” izohi; “Saqlash” pastdan 34 px balandlikda, matn bo‘sh bo‘lsa kulrang. Yuklanishda aylanuvchi indikator, xatolikda qayta urinish holati.

## 4. Mantiqiy/biznes test

- [ ] 5.11 taxtadagi “Rasm qo‘shish” hali ishlamaydi (sahifa joriy rasmini saqlaydi).
