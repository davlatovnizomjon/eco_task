# Internet yo‘q dialogi — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] “Qayta urinish” haqiqiy so‘rov yuboradi (`GET support/`); serverdan ISTALGAN javob (404 yoki 500 ham) “internet bor” hisoblanadi, faqat ulanish xatosi “internet yo‘q”.

## 2. Mobil/Web integratsiya testi

- [ ] Tarmoq o‘chiq bo‘lsa dialog xato bergan ekran ustida ochiladi; tashqariga bosish va orqaga tugmasi uni YOPMAYDI.
- [ ] Hali internet yo‘q paytda “Qayta urinish”: tugmada faqat aylanuvchi indikator (yozuvsiz) qisqa ko‘rinadi, dialog qoladi va matnida “Hali ulanish yo‘q…” yoziladi.
- [ ] Internet qaytgach “Qayta urinish”: dialog yopiladi va ekran qayta yuklanadi (mijoz bosh sahifasida o‘qilmaganlar soni va buyurtmalar ro‘yxati qayta so‘raladi).
- [ ] Bir vaqtda bir nechta so‘rov xato bersa BITTA dialog ochiladi.
- [ ] “Internet yo‘q” xatosi hech qachon xato holati sifatida chizilmaydi; dialog orqasidagi sahifa bo‘sh.

## 3. UI testi

- [ ] Karta eni 326 px, burchak 20 px, 56 px sariq belgi (wifi o‘chiq), sarlavha 18 px, izoh 15 px, bitta yashil 46 px tugma; orqa ekran xiralashadi.
- [ ] Ikkala mavzu to‘g‘ri; 320 px da toshmaydi.
