# Suhbat (admin)

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

- [ ] Sarlavha “Chat” va “N onlayn”; bosilsa yoki menyudan “A’zolar” (onlaynlar tepada, rollar bilan).
- [ ] Menyu: qidirish, fayllar, ovozni o‘chirish/yoqish, a’zolar. Vazifa chatida menyu yo‘q.
- [ ] Xabarni bosib turish: javob, nusxa, qadash, tahrirlash (o‘ziniki), o‘chirish; qadalgan banner yopiladi.
- [ ] Matn, rasm/fayl biriktirish, bosib turib ovoz yozish; bo‘sh holat va skeleton; oflayn belgisi va qayta yuborish.
- [ ] 3.1–3.10 taxtalar: sarlavhada dumaloq guruh belgisi; sahifa oq; boshqalarning pufakchalari kulrang, 32 px avatar bilan. Xabarni bosib turish ekranni xiralashtiradi, xabarni ko‘rinishda qoldiradi va panel ochadi (javob, nusxa, “Qadash”/qadashni olib tashlash, o‘ziniki uchun tahrirlash, qizil o‘chirish). Qadalgan qatorda (“Qadalgan xabar”, yashil chiziq, pin belgisi) yopish tugmasi yo‘q; pin xabar menyusidan olinadi.
- [ ] Kirish paneli: tik turgan skrepka, 44 px maydon va dumaloq tugma — bo‘sh paytda mikrofon (bosib turib yozish), yozganda yuborish samolyoti. Yozish paytida maydon o‘rniga qizil nuqta, soat va “Bekor qilish uchun suring” chiqadi; tugma halqali 76 px doiraga o‘sadi, chapga surilsa qizil bo‘ladi. Yuklanishda to‘liq sahifa: yaltiraydigan pastki sarlavhali bar, pufakcha skeleton va panel.
- [ ] “A’zolar” varaqasida yopish X va yashil onlayn sonli “N a’zo · N onlayn” yozuvi bor. Joylashuv xabarlari (taxta 3.1) hali qo‘llab-quvvatlanmaydi.
- [ ] Skrepka varaqasi: kamera, galereya, hujjat va “Joylashuv”. “Joylashuv” telefon joyini o‘qiydi (ruxsat bir marta so‘raladi; rad etilsa yoki joylashuv o‘chiq bo‘lsa — “Joylashuvni aniqlab bo‘lmadi…” toasti), manzil qatorini topadi va joylashuv xabarini yuboradi: `POST conversations/{id}/messages/` yoki `message.send` kadri `latitude`, `longitude`, `place` bilan; xabarda `location {latitude, longitude, place}` bo‘ladi. Pufakchada qizil pinli chizilgan xarita (bosilsa xarita ilovasi ochiladi) va manzil qatori ko‘rinadi. Bitta koordinata yoki chegaradan chiqqani 400 beradi.
- [ ] Ovozli xabar: bosib turib tepaga suring (tugma ustida qulf belgisi) — qulflanadi; barmoq ko‘tarilsa ham yozish davom etadi, axlat tugmasi bekor qiladi, dumaloq tugma yuboradi. Chapga surish avvalgidek bekor qiladi.
