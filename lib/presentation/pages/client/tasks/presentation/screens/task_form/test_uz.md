# Yangi buyurtma va tahrirlash formasi (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] `POST tasks/` sarlavha, tavsif, manzil, `due_date`, `due_time`, `agreed_value`, `currency`, `attachment_ids` bilan; tasdiqlanmagan mijozga 403 `profile_not_verified`.
- [ ] `PATCH tasks/{id}/` faqat “Yangi” holatda; keyin 403 va xato oynasi.
- [ ] Rasm yuklash `POST files/`; 10 tadan ko‘pi limit xabari bilan rad etiladi.
- [ ] Xarita nuqtasi ikkala koordinatani talab qiladi (aks holda 400).

## 2. Mobil/Web integratsiya testi

- [ ] Bitta sahifa: Sarlavha, Tavsif, Rasmlar, Manzil, Sana va vaqt, Narxi (so‘m / $), “Yuborish”.
- [ ] Sarlavha, manzil yoki sana bo‘sh bo‘lsa birinchi sabab ko‘rsatiladi va maydon qizaradi; hech narsa yuborilmaydi.
- [ ] Sana oynasi: bugundan boshlab oy kalendari, 09:00–17:00 vaqtlar va “Tanlash”; tanlangan vaqt `24-noyabr, 10:00` ko‘rinishida.
- [ ] Narx yozilganda minglar guruhlanadi; valyuta tugmasi so‘m / $ ni almashtiradi.
- [ ] Rasmlar: punktir kamera katagi galereyadan rasm qo‘shadi, kichik rasmlarda “x” bor.
- [ ] Yuborilayotganda tugma aylanadi va maydonlar qulflanadi; muvaffaqiyatda xabar chiqadi, sahifa yopiladi, yangi buyurtma bosh ro‘yxatda ko‘rinadi.
- [ ] Tahrirlash buyurtma ma’lumoti bilan to‘ldirilgan ochiladi, tugma “Saqlash”.

## 3. UI testi

- [ ] Klaviatura ochiq bo‘lganda ham 320 px da toshmaydi.
- [ ] Ikkala mavzu to‘g‘ri; har maydonda ko‘rinadigan yorliq bor.
- [ ] 4.1 taxta: sarlavha, tavsif, rasmlar (72 px PUNKTIR kamera katagi), o‘ng tomonida xarita tugmasi bor manzil (hozircha faqat “Xaritadan belgilash tez orada qo‘shiladi” toasti — xaritadan tanlash hali yo‘q), sana va vaqt, narx; “Yuborish” tugmasi pastga mahkamlangan (chetdan 34 px, klaviatura ochiqda uning ustida), maydonlar esa skroll bo‘ladi.
- [ ] Sana oynasi (4.2 taxta, aylanma): X li sarlavha; uchta g‘ildirak — bugundan bir yilgacha kunlar (“Sesh, 24-noy”), soat 00–23 va daqiqa 00/15/30/45 (soat va daqiqa aylanib davom etadi); o‘rtadagi qator kulrang yo‘lakda katta va qalin, qolganlari xiralashadi; “Tanlangan: Payshanba, 26-noyabr · 10:00” g‘ildiraklarga qarab yangilanadi; yangi buyurtmada ertaga 10:00 dan, qayta ochilganda tanlangan vaqtdan boshlanadi; “Tanlash” shu vaqtni qaytaradi; X, g‘ildiraklardan tashqarida pastga surish yoki tashqariga bosish o‘zgarishsiz yopadi.
- [ ] YANGI buyurtma (“+”) ochilganda sahifa pastdan ko‘tarilib, asta paydo bo‘ladi; orqaga tugmasida yoki yuborilgandan keyin shu yo‘l bilan pastga tushadi (buyurtmani tahrirlash avvalgidek yondan ochiladi; yangi buyurtma sahifasida surib orqaga qaytish yo‘q).
- [ ] so‘m / $ bosilganda yashil belgi o‘sha tomonga sirg‘alib o‘tadi, yozuv ranglari silliq almashadi.
- [ ] Rasm katagi bosilganda darhol galereya ochiladi (bir nechta rasm tanlash mumkin): tanlov oynasi ham, kameraga olish ham, hujjat ham yo‘q. Bekor qilinsa hech narsa qo‘shilmaydi.
- [ ] Rasm katagi, har bir kichik rasm va uning “x” tugmasi bosilganda shakliga mos bosilish (inkwell) effekti chiqadi.
