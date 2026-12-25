# Vazifa tafsiloti (admin) — 2.1–2.6, 2.8–2.11 taxtalar

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

- [ ] Sarlavha: orqaga tugmasi, kod (`ECO-2041`) va faqat vazifa ochiq paytda uch nuqta tugmasi. Sahifa — oralari 10 px kartochkalar ustuni, pastga mahkamlangan tugmalar ostidan aylanadi; yuklanish aylanuvchi indikator bilan, tortib yangilash yo‘q.
- [ ] Bosh kartochka: chap cheti holat rangida, nuqta va holat nomi, sarlavha, tavsif va ko‘pi bilan to‘rtta kvadrat rasm; ko‘p bo‘lsa to‘rtinchisi ustida “+N” (N — ko‘rinmagan rasmlar soni). Rasm bosilsa, ko‘rgich o‘sha rasmdan ochiladi.
- [ ] Ma’lumotlar: “Manzil” (bir qator, o‘q belgisi, manzil oynasini ochadi), “Belgilangan vaqt”, “Yaratilgan” (qurilma vaqtida) va “Narxi”. Yo‘q qiymatlar kulrang (“Kelishilmagan”, “Vaqt belgilanmagan”, “Manzil ko‘rsatilmagan”); bekor qilingan yoki bajarilmagan vazifada narx ustidan chizilgan. Pulni ko‘rishi mumkin bo‘lmaganlarga narx qatori chiqmaydi.
- [ ] Mijoz kartochkasi telefon ma’lum bo‘lsa dumaloq qo‘ng‘iroq tugmasi bilan (`client_phone`, faqat xodimlarga); bajarilgan vazifada ko‘rinmaydi.
- [ ] 2.1, ochiq va xodimsiz: “Xodim biriktirilmagan” punktir kartochkasi ham, “Xodim biriktirish” tugmasi ham formani xodimlar oynasi bilan ochadi.
- [ ] 2.2, ochiq va jamoali: “Jamoa / N ta xodim”, ko‘pi bilan uchta avatar va “+N”; “Bajarishga yo‘naltirish” ishni boshlaydi (`to_status: IN_PROGRESS`) va sahifa 2.3 ga aylanadi.
- [ ] 2.3, bajarilmoqda: “Bajarildi” vazifani yakunlaydi (`COMPLETED`); “Bajarilmadi” shu nomli sabab oynasini ochadi va vazifani yozilgan sabab bilan `FAILED` qiladi. So‘rov ketayotganda tugmalar bosilmaydi; xato bo‘lsa toast chiqadi, vazifa o‘zgarmaydi.
- [ ] 2.4, bajarildi: menyu va tugmalar yo‘q; summalar bo‘lsa “Hisob-kitob” (kelishilgan narx, mijoz bergan, harajat, foyda = bergan − harajat, manfiy bo‘lsa qizil).
- [ ] 2.5, bekor qilingan yoki bajarilmagan: menyu va tugmalar yo‘q; sabab kartochkasida sabab va kuni.
- [ ] 2.6: uch nuqta sarlavha ostida 236 px menyuni ochadi — Tahrirlash, Ulashish, Vazifani bekor qilish (qizil); tashqarisi bosilsa yopiladi.
- [ ] 2.8: bekor qilish oynasida sarlavha ostida kod, X va “Sabab mijoz va jamoaga yuboriladi.” izohi bor; sabab yozilmaguncha qizil tugma kulrang; oyna klaviatura bilan ko‘tariladi.
- [ ] 2.9: manzil oynasi to‘liq manzil va “Xaritada ochish” tugmasini ko‘rsatadi (nuqta bo‘lmasa manzilni qidiradi).
- [ ] 2.10: “Jamoa” oynasi balandligi o‘zgarmas, ichi aylanadi; har qatorda bosiladigan telefon va qo‘ng‘iroq tugmasi (qurilma qo‘ng‘iroq qila olmasa raqam nusxalanadi).
- [ ] Suzuvchi oynalar iOS’da pastdan 24 px balandda turadi (taxtadagi 12 ning ikki barobari — loyiha egasining qarori).
- [ ] 2.11: umumiy `PhotoViewer` — dumaloq X, suriladigan rasm, markazda kichik rasmlar, tanlangani oq halqali, qolganlari xira.
- [ ] Tasdiq kutayotgan mijoz buyurtmasida (“Kutilmoqda”) faqat “Tasdiqlash” tugmasi (`to_status: OPEN`) va menyu bor.
- [ ] Barcha belgilar `assets/icons/` dagi SVG fayllar.
