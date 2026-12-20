# Toast — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] Tegishli emas: toast hech qanday endpointni chaqirmaydi va repository yoki blocga ega emas.

## 2. Mobil/Web integratsiya testi

- [ ] Istalgan ekrandan `showToast(context, message, kind: ...)` toastni ko‘rsatadi, ekranda `Stack` yoki o‘rin tutuvchi widget kerak emas; kirish ekranining bo‘sh maydon va noto‘g‘ri parol toastlari shu orqali chiqadi.
- [ ] Toast root overlayda yashaydi: keyin ochilgan oyna va dialoglar ustida qoladi, sahifa almashsa ham vaqti tugaguncha turadi.
- [ ] Biri ko‘rinib turganda ikkinchisi chiqsa, birinchisini darhol almashtiradi (ekranda hech qachon ikkita emas).
- [ ] Toast ostidagi narsaga bosish undan o‘tib ketadi.
- [ ] Toast 3 soniyadan keyin (yoki berilgan `duration`) o‘zi yo‘qoladi; yopish tugmasi yo‘q.

## 3. UI testi

- [ ] “Toast xabarlari” taxtasiga mos: oq, chegarali, 16 px burchakli, yumshoq soyali quti, matniga yarasha enli (ko‘pi bilan 340 px, kamida 40 px baland), 14 px o‘rtacha qalin matn; muvaffaqiyatda yashil belgili doira, xatoda qizil x doira, neytralda belgi yo‘q.
- [ ] Tepada, o‘rtada, status bardan 8 px pastda turadi (klaviatura uni yopmaydi).
- [ ] Chiqishda paydo bo‘lib tepadan tushadi (taxminan 400 ms), ketishda sekinroq, xiralashib tepaga siljiydi (taxminan 700 ms), birdan yo‘qolmaydi.
- [ ] Uzun xabar ko‘pi bilan ikki qatorga o‘tadi, so‘ng “…”; och va to‘q mavzuda to‘g‘ri o‘qiladi.

## 4. Mantiqiy/biznes test

- [ ] Ekrani vaqtidan oldin yopilgan toast ham belgilangan vaqtda yo‘qoladi va overlayda hech narsa qoldirmaydi.
- [ ] Ketma-ket tez chaqiruvlardan oxirida bitta overlay yozuvi qoladi.
