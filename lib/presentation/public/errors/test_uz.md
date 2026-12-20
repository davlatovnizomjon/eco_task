# Xato holati — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] “Qayta kirish” (401) bosilganda hech qanday so‘rov yuborilmaydi: backend tokeni allaqachon yaroqsiz, sessiya mahalliy tozalanadi.

## 2. Mobil/Web integratsiya testi

- [ ] 401 xatosida “Sessiya tugadi” holati chiqadi va sessiya tugma bosilguncha qoladi.
- [ ] “Qayta kirish” (`SessionExpiredBloc`) tokenlar, saqlangan hisob va butun keshni o‘chiradi, so‘ng kirishni ochadi — avval tugmada 2 soniya faqat indikator ko‘rinadi; ishlayotganda ikkinchi bosish hech narsa qilmaydi; boshqa foydalanuvchi bo‘lib kirilganda oldingisining keshdagi ma’lumoti ko‘rinmaydi.
- [ ] Qayta urinish variantlari (vaqt tugadi, 404, 500, noma’lum) ekranning qayta urinishini chaqiradi; 403 va 429 da tugma yo‘q; “internet yo‘q” hech narsa chizmaydi (uning dialogi chiqadi).

## 3. UI testi

- [ ] 88 px yumaloq rangli tile, belgi rangidagi yumshoq soya, 20/26 qalin sarlavha, 14/20 kulrang izoh (eng ko‘pi 300 px), 48 px yashil tugma; olti variant faqat belgi, rang va matn bilan farq qiladi; ikkala mavzu to‘g‘ri.
