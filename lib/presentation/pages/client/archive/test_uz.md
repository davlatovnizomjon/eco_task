# Arxiv (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] `GET tasks?status=done,fail,canc&sort=created` (o‘z `ArchiveBloc` i); 1-sahifa BITTA so‘rov; keyingisi faqat oxiriga yaqinlashganda.
- [ ] Auth xatosi → 401 → kirish; mijoz faqat o‘z buyurtmalarini oladi.
- [ ] Avval kesh: qayta ochilganda kartalar darhol, so‘ng yangisi.

## 2. Mobil/Web integratsiya testi

- [ ] Menyu → Buyurtmalar tarixi: yopilgan buyurtmalar yangisi birinchi, shu sarlavha va “Hammasi / Bajarilgan / Bekor qilingan” tablari ostida (oxirgisiga bajarilmaganlar ham kiradi); yuklanayotganda skelet kartalar.
- [ ] Tablar faqat bosish bilan almashadi; chapga-o‘ngga surish hech narsa qilmaydi. Har bir tab birinchi ochilganda o‘z so‘rovini yuboradi (`status=done` yoki `status=fail,canc`), qaytib kelganda kartalari va skroll joyi saqlanadi, 20 tadan sahifalanadi.
- [ ] Bo‘sh tabda tablar ostida tarix belgisi, “Hozircha tarix bo‘sh” va “Bajarilgan va bekor qilingan buyurtmalar shu yerda ko‘rinadi”, tortib yangilash yo‘q; birinchi yuklash xatosida turiga mos xato holati va qayta urinish tugmasi.
- [ ] Bosilsa buyurtma ochiladi (menyusida tahrirlash va bekor qilish yo‘q); tortib yangilash yangi 1-sahifa kelguncha eski kartalarni ko‘rsatib turadi.

## 3. UI testi

- [ ] Tanlangan tab yashil fonli, oq yozuvli (boshqaruv 48 px, yozuv 15 px); app bardan tablargacha 12 px, tablardan birinchi kartagacha 12 px, kartalar orasi 12 px.
- [ ] 320 px da toshmaydi; ikkala mavzu to‘g‘ri; rang: Bajarildi yashil, Bekor qilindi qizil.
- [ ] Keyingi sahifa yuklanayotganda ro‘yxat ostidagi spinner platformaniki: iOS’da kulrang g‘ildirak, Android’da yashil halqa.
- [ ] Ro‘yxat pastga surilganda tab bar yig‘ilib yo‘qoladi (ikkala tomonga ham taxminan 450 ms); tepaga surish boshlanishi bilan (ro‘yxat o‘rtasida ham) qaytadi. Tab almashtirilsa yana ko‘rinadi; ekrandan arzimas uzun ro‘yxatda yashirinmaydi.
