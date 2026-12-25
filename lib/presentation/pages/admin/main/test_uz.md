# Admin UI (bosh sahifa + yon menyu) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerdagi hech narsa ishga tushirilmaydi.

## 1. API testi

- [ ] O‘z endpointlari yo‘q: bosh sahifa o‘z bo‘limlarining repozitoriylaridan foydalanadi; ularning rejalariga qarang.
- [ ] Auth xatosi: istalgan ekranda muddati o‘tgan token → 401 → sessiya tozalanadi va router kirish ekraniga qaytadi.

## 2. Mobil/Web integratsiya testi

- [ ] `jamshid` (admin) sifatida kiring: bosh sahifa — vazifalar ro‘yxati (“Vazifalar”); pastki tab bar YO‘Q va dashboard YO‘Q.
- [ ] Haqiqiy yoki emulyatsiya qilingan Android/iOS qurilmada `AppConfig.useMockData = true` bilan va yana jonli API bilan ishga tushiring.

## 3. UI test

- [ ] Sarlavha (1.x taxtalar): burger (yon menyuni ochadi), qalin 20 px “Vazifalar”, qizil o‘qilmagan nishonli qo‘ng‘iroqcha (bildirishnomalarni ochadi) va “+” (yangi vazifa shaklini ochadi); yarim shaffof sirt, ostida ingichka chiziq.
- [ ] Qo‘ng‘iroq va chat nishonchalari bosh sahifa ochilishi bilan, hech narsa bosilmasdan yuklanadi.
- [ ] Uning ostida 44 px qidiruv maydoni va 44 px filtr tugmasi (vazifalar rejasiga qarang).
- [ ] Yumaloq chat tugmasi o‘ng pastda (58 px, yashil gradient, o‘ng chetdan 20 px): yuqori o‘ng burchagida oq o‘qilmagan nishon, har 2,4 soniyada kengayib so‘nadigan ikkita halqa va chat belgisining qisqa silkinishi; “harakatni kamaytirish” yoqilgan bo‘lsa, hech narsa qimirlamaydi. Bosilsa umumiy chat ochiladi; qaytganda nishonlar yangilanadi.
- [ ] 320 px va 768 px kenglikda toshib ketish yoki kesilish yo‘q; yorug‘ va qorong‘i mavzular to‘g‘ri o‘qiladi; o‘zbek lotin, o‘zbek kirill va rus tillari yetishmayotgan kalitlarsiz ko‘rinadi.

## 4. Mantiqiy/biznes test

- [ ] “Hisobot” va “Sozlamalar” yon menyudan ochiladigan alohida ekranlar (Orqaga belgisi bilan); orqaga qaytilsa, vazifalar ro‘yxati ochiladi.
- [ ] Menyudan chiqish tasdiq so‘raydi, sessiyani tozalaydi va kirish ekraniga qaytaradi.

## 5. Yon menyu (4.1 taxta)

- [ ] Burger menyuni ochadi (eni 304 px, o‘ng chetida 24 px burchak, xira parda): hisob sarlavhasi (64 px avatar, ism 16 px qalin, telefon), so‘ng aynan to‘rt qator — “Hisobot”, “Sozlamalar”, “Profilni tahrirlash” va “Til” (o‘ngda joriy til) — hamda pastda chiziq ostida qizil “Chiqish” (tasdiq so‘raydi). “Admin” belgisi, mavzu qatori va “Login va parol” qatori YO‘Q.
- [ ] “Til” (4.3 taxta) pastki varaqa emas, qator ostida ochiladigan kichik popover (eni 200 px, burchak 16 px): bayroq va nom — O‘zbekcha, Ўзбекча, Русский — chiziqlar bilan ajratilgan; joriy til qalin va yashil belgili. Birini tanlash butun ilovani darrov almashtiradi, saqlanadi va popoverni yopadi; tashqariga bosish o‘zgartirmasdan yopadi.
- [ ] Qator bosilganda inkwell chiqadi; ochilgan ekran ortida menyu ochiq qoladi.
