# Bosh sahifa buyurtmalari (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] `GET tasks?status=fresh,prog,rev&sort=due` (o‘z `MainOrdersBloc` i); 1-sahifa BITTA so‘rov; keyingisi faqat oxiriga yaqinlashganda.
- [ ] Ro‘yxat javobi IXCHAM: mijoz uchun har qatorda faqat `id, number, title, status, due_date, due_time, agreed_value, currency, address, created_at` bor (tavsif, odamlar, ustuvorlik, yaratuvchi, koordinatalar, ilovalar yo‘q); to‘liq buyurtma karta ochilganda detail so‘rovidan keladi.
- [ ] Auth xatosi: muddati o‘tgan token → 401 → sessiya tozalanadi.
- [ ] Avval kesh: qayta ochilganda kartalar darhol, so‘ng yangisi; yangilash xatosida kesh qoladi va xato oynasi chiqadi.
- [ ] Mijoz faqat o‘z buyurtmalarini oladi.

## 2. Mobil/Web integratsiya testi

- [ ] Yuklanayotganda beshta shimmer skelet karta (kod va belgi qatori, sarlavha qatori, manzil va sana qatorlari, chiziq va narx qatori — kartochka ramkasi) va pastki tugma YO‘Q; sarlavha (avatar, ism, tugmalar) hech qachon shimmer bo‘lmaydi, u allaqachon ma’lum.
- [ ] Faol buyurtma yo‘q: yumaloq belgi, “Hozircha faol buyurtma yo‘q”, “Birinchi buyurtmangizni hoziroq bering” va matn ostida konturli “Buyurtma berish” tugmasi (pastki tugma yo‘q); buyurtmalar bo‘lsa to‘ldirilgan tugma kartalar ostida.
- [ ] Birinchi yuklash xato bo‘lsa, xatolik turiga mos holat chiziladi (internet yo‘q, vaqt tugadi, 404, 401, 403, 429, 500 yoki noma’lum); qayta urinish tugmasi qayta yuklaydi; ustida oyna ochilmaydi.
- [ ] 401 xatosida “Sessiya tugadi” holati chiqadi; “Qayta kirish” tugmasi tokenlar, saqlangan hisob va barcha kesh ma’lumotlarini o‘chiradi va kirish ekranini ochadi; boshqa mijoz bo‘lib kirilganda oldingisining keshdagi buyurtmalari ko‘rinmaydi.
- [ ] Tortib yangilash eski kartalarni (yangilash indikatori bilan) ko‘rsatib turadi va yangi sahifa kelganda ularni almashtiradi; kartaga bosilsa buyurtma ochiladi.

## 3. UI testi

- [ ] 320 px da toshmaydi; ikkala mavzu to‘g‘ri.
