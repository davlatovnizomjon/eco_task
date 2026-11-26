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
- [ ] Rasmlar: punktir kamera katagi rasm qo‘shadi, kichik rasmlarda “x” bor.
- [ ] Yuborilayotganda tugma aylanadi va maydonlar qulflanadi; muvaffaqiyatda xabar chiqadi, sahifa yopiladi, yangi buyurtma bosh ro‘yxatda ko‘rinadi.
- [ ] Tahrirlash buyurtma ma’lumoti bilan to‘ldirilgan ochiladi, tugma “Saqlash”.

## 3. UI testi

- [ ] Klaviatura ochiq bo‘lganda ham 320 px da toshmaydi.
- [ ] Ikkala mavzu to‘g‘ri; har maydonda ko‘rinadigan yorliq bor.
