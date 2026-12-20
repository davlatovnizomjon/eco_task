# Bosh sahifa buyurtmalari (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] `GET tasks?status=fresh,prog,rev&sort=created` (backendda `ordering=-created_at`) (o‘z `MainOrdersBloc` i); 1-sahifa BITTA so‘rov; keyingisi faqat oxiriga yaqinlashganda.
- [ ] Ro‘yxat javobi IXCHAM: mijoz uchun har qatorda faqat `id, number, title, status, due_date, due_time, agreed_value, currency, address, created_at` bor (tavsif, odamlar, ustuvorlik, yaratuvchi, koordinatalar, ilovalar yo‘q); to‘liq buyurtma karta ochilganda detail so‘rovidan keladi.
- [ ] Auth xatosi: muddati o‘tgan token → 401 → sessiya tozalanadi.
- [ ] Avval kesh: qayta ochilganda kartalar darhol, so‘ng yangisi; yangilash xatosida kesh qoladi va xato oynasi chiqadi.
- [ ] Mijoz faqat o‘z buyurtmalarini oladi.

## 2. Mobil/Web integratsiya testi

- [ ] Yuklanayotganda uchta shimmer skelet karta (kod va belgi qatori, sarlavha qatori, manzil va sana qatorlari, chiziq va narx qatori — kartochka ramkasi); sarlavha (avatar, ism, tugmalar) hech qachon shimmer bo‘lmaydi, u allaqachon ma’lum.
- [ ] Faol buyurtma yo‘q (bu holatda tortib yangilash yo‘q): yumaloq belgi, “Hozircha faol buyurtma yo‘q”, “Birinchi buyurtmangizni hoziroq bering” va matn ostida konturli “Buyurtma berish” tugmasi; buyurtmalar bo‘lsa kartalar ostida tugma YO‘Q (buyurtma sarlavhadagi “+” orqali beriladi) va oxirgi karta tizim paneli ostida qolmaydi.
- [ ] Birinchi yuklash xato bo‘lsa, xatolik turiga mos holat chiziladi (internet yo‘q, vaqt tugadi, 404, 401, 403, 429, 500 yoki noma’lum); qayta urinish tugmasi qayta yuklaydi; ustida oyna ochilmaydi.
- [ ] 401 xatosida “Sessiya tugadi” holati chiqadi; “Qayta kirish” tugmasi tokenlar, saqlangan hisob va barcha kesh ma’lumotlarini o‘chiradi va kirish ekranini ochadi; boshqa mijoz bo‘lib kirilganda oldingisining keshdagi buyurtmalari ko‘rinmaydi.
- [ ] Tortib yangilash eski kartalarni (yangilash indikatori bilan) ko‘rsatib turadi va yangi sahifa kelganda ularni almashtiradi; kartaga bosilsa buyurtma ochiladi.

## 3. UI testi

- [ ] 320 px da toshmaydi; ikkala mavzu to‘g‘ri.
- [ ] Oraliqlar, yuklanishda ham, ma’lumot bilan ham: app bardan birinchi kartagacha 12 px, kartalar orasi 12 px, oxirgi kartadan pastda 24 px (Android’da tizim navigatsiya paneli ustidan).
- [ ] Eng yangisi tepada: “+” orqali hozirgina berilgan buyurtma, sanasidan qat’i nazar, forma yopilganda BIRINCHI kartochka bo‘lib turadi; ko‘rinishi uchun tasdiqlash kerak emas, toast faqat “Buyurtma yuborildi” deydi.
- [ ] Buyurtmani bekor qiling (bildirishnomadan ochilgan bo‘lsa ham) va bosh sahifaga qayting: kartochka allaqachon yo‘q, skelet yoki spinner chiqmaydi, buyurtma tarixda “Bekor qilingan” bo‘limida turadi. Tahrirlangan buyurtma kartochkasi ham shunday yangilanadi.
