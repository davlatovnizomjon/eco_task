# Vazifa tafsiloti (admin) — 2.6–2.15

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

- [ ] Bosh qism (nom, tavsif, rasmlar), ma’lumotlar (holat, manzil oynasi, sana, narx), qo‘ng‘iroq tugmali mijoz kartochkasi, “Jamoa” oynasi.
- [ ] Ochiq vazifada “⋯” menyu (tahrirlash, ulashish, sabab bilan bekor qilish) va chat tugmasi; bajarilgan va bekor qilinganda yo‘q.
- [ ] Xodim yo‘q → punktir kartochka va “Xodim biriktirish” (forma xodim oynasi bilan ochiladi). Tekshiruvda → “Tasdiqlash” vazifani yakunlaydi.
- [ ] Summalari bor bajarilgan vazifada “Hisob-kitob”: kelishilgan narx, mijoz bergan, harajat, foyda = bergan − harajat. Bekor qilinganda sabab kartochkasi.
- [ ] Mijoz telefoni faqat boshqaruv xodimlariga yuboriladi (`client_phone`).
- [ ] “Tekshiruvda” turgan mijoz buyurtmasi: faqat “Tasdiqlash” tugmasi (chat, biriktirish kartasi va jamoa yo‘q); tasdiqlash (`POST tasks/{id}/transition/` `{to_status: OPEN}`) uni “Yangi” qiladi. “⋯” menyusi orqali bekor qilish mumkin. Ro‘yxat filtrida “Tekshiruvda” guruhi bor. Natijani tasdiqlash endi yo‘q.
- [ ] Tugmalar (chat + “Tahrirlash”/“Xodim biriktirish” yoki “Tasdiqlash”) pastdan 34 px balandlikda mahkamlangan; sahifada tortib yangilash yo‘q, yuklanish aylanuvchi indikator bilan. Bekor qilish varaqasida X bor va qizil tugma sabab yozilmaguncha o‘chiq. Manzil varaqasi (X, pin belgili chegarali karta, “Xaritada ochish” doim; pin bo‘lmasa manzilni qidiradi) va “Jamoa” varaqasi (X, chiziqlar, bosiladigan telefon, qo‘ng‘iroq tugmasi, bo‘lmasa nusxalash) 2.8, 2.13 va 2.14 taxtalariga mos. Rasm ko‘rgich — yagona umumiy `PhotoViewer` (taxta 2.15): dumaloq X, suriladigan rasm, tanlangani oq ramkali kichik rasmlar qatori; barcha bo‘limlarda bir xil.
