# Vazifalar ro‘yxati (admin bosh sahifasi) — 1.1–1.9 taxtalar

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

- [ ] 1.1 taxta: sarlavha ostida 44 px qidiruv maydoni (lupa va “Qidirish”), 44 px filtr tugmasi va kartochkalar (`AdminTaskCard`) bir-biridan 10 px masofada. Ular birga aylanadi; sarlavha joyida qoladi.
- [ ] Kartochka: 4 px chap chekka, 7 px nuqta va holat nomi holat rangida — “Kutilmoqda” (sariq, mijoz buyurtmasi tasdiq kutmoqda), “Ochiq” (kulrang), “Bajarilmoqda” (ko‘k), “Bajarildi” (yashil), “Bekor qilindi” (qizil; bekor qilingan ham, bajarilmagan ham). Keyin kod (`ECO-2041`), nom (bir qator) va belgili to‘rt qator: manzil, sana va vaqt (`24-noyabr 2026, 15:00`), ijrochi (`Murod Y. +2`) va narx (qalin).
- [ ] Yo‘q qiymat kulrang o‘rinbosarda yoziladi: “Manzil ko‘rsatilmagan”, “Vaqt belgilanmagan”, “Biriktirilmagan”, “Kelishilmagan”. Pulni ko‘rishga haqqi yo‘q kishilarda narx qatori yo‘q.
- [ ] 1.2 taxta: ro‘yxat aylantirilgach sarlavha yumshoq soya tashlaydi, qidiruv qatori kartochkalar bilan birga ketadi va taxminan bir yarim ekrandan keyin chat tugmasi ustida 44 px yumaloq “Tepaga qaytish” tugmasi paydo bo‘lib, tepaga qaytaradi.
- [ ] 1.3 / 1.4 taxtalar: filtr tugmasi “Holat bo‘yicha saralash” ni ochadi — pastdan 12 px balandda suzuvchi, ortida och parda bor kartochka, yopish tugmasi va qatorlar: Hammasi (bo‘sh halqa), Kutilmoqda, Ochiq, Bajarilmoqda, Bajarildi, Bekor qilindi (rangli nuqtalar); tanlangan qator qalin. Birini tanlash dialogni yopadi va ro‘yxatni filtrlaydi. Hammasidan boshqa guruh tanlanganda tugma yashil tusli va nuqtali bo‘ladi.
- [ ] 1.5 taxta: fokusdagi qidiruv maydonida 1,5 px yashil chegara bor, lupa yo‘q, faqat kursor va maslahat matni.
- [ ] 1.6 / 1.7 taxtalar: yozilgan matn yumaloq kulrang tozalash tugmasi bilan ko‘rinadi, tugma maydonni bo‘shatib, ro‘yxatni qaytaradi; so‘rov qisqa to‘xtashdan keyin ketadi; maydon skelet (1.6) va mos kartochkalar (1.7) tepasida qoladi.
- [ ] 1.8 taxta: natija topilmasa, maydondan 64 px pastda markazda “Hech narsa topilmadi” va “Boshqa so‘z bilan qidirib ko‘ring” chiqadi; bu bo‘sh sahifa aylanmaydi, sakramaydi va tortib yangilanmaydi. Qidiruvsiz bo‘sh ro‘yxat bo‘sh holat matnini ko‘rsatadi.
- [ ] 1.9 taxta: birinchi sahifa yuklanguncha qidiruv qatori ostida yaltiraydigan bloklardan iborat uchta skelet kartochka turadi (kulrang chekka, kod va holat qatori, nom va to‘rt belgili qator).
- [ ] Yuklash xatosida tortib yangilash qoladi va qayta urinish bilan xato ko‘rsatiladi; oxiriga yaqinlashganda keyingi sahifa yuklanadi; kartochka bosilsa tafsilotlari ochiladi; “+” yangi vazifa formasini ochadi.
