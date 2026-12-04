# Biz haqimizda (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] `GET legal/about/` → `{title, message, updated_at, image_url, instagram, instagram_url}`; xatboshilar bo‘sh qator bilan ajratiladi; admin panelda kiritilmagan rasm va Instagram maydonlari bo‘sh keladi.
- [ ] Avval kesh: ikkinchi ochilishda matn darhol ko‘rinadi.

## 2. Mobil/Web integratsiya testi

- [ ] Menyu → Biz haqimizda: rasm ekranning eng tepasigacha chiqadi (status bar ostida 220 px; rasm bo‘lmasa barg belgili och yashil maydon), ustida faqat dumaloq orqaga tugmasi, so‘ng oq maydonda sarlavha va xatboshilar; yuklanayotganda faqat oddiy platforma spinneri (shimmer yo‘q).
- [ ] Instagram akkaunti kiritilgan bo‘lsa pastda “Instagramda kuzating / @nom / O‘tish” kartasi turadi: u ekran pastiga mahkamlangan (skroll bo‘lmaydi, rasm va matn uning ortidan o‘tadi) va sahifani ilovadan tashqarida ochadi; ochilmasa xato toasti. Akkaunt bo‘lmasa karta yo‘q.
- [ ] Yuklash xatosida qayta urinish holati. Bu sahifada tortib yangilash YO‘Q: qayta ochilganda qayta yuklanadi.

## 3. UI testi

- [ ] 320 px da toshmaydi; ikkala mavzu to‘g‘ri.
- [ ] Hech narsa e’lon qilinmagan bo‘lsa (404 `legal_document_not_found` yoki bo‘sh sarlavha va matn): barg belgisi, “Ma’lumot hali qo‘shilmagan” va “Kompaniya haqidagi ma’lumotlar tez orada shu yerda paydo bo‘ladi”; rasm maydoni va xato toasti yo‘q; surilsa qimirlamaydi (skroll ham, sakrash ham yo‘q).
- [ ] Animatsiya: yuqoriga surilganda rasm parallaks bilan yig‘iladi, bar oqaradi va “Biz haqimizda” paydo bo‘ladi (orqaga ham shunday); ochilishda sarlavha, xatboshilar va Instagram kartasi ketma-ket xiralikdan chiqib ko‘tariladi. Yuklanish, bo‘sh va xato holatida odatdagi bar turadi.
- [ ] Status bar: ochiq rasm ustida soat va batareya oq; bar oqargach (va rasm bo‘lmasa) och mavzuda qora. Sahifadan chiqilgach boshqa ekranlarda yana qora.
