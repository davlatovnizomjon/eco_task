# Bildirishnomalar (admin) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

### `NotificationsRepository.getInbox` — GET `notifications?group=…`

- [ ] Muvaffaqiyat: `all`, `unread`, `review`, `deadlines`, `expenses` → 200, a paged list with `unread` bilan; tahlil qilingan model javobga mos keladi.
- [ ] Auth xatosi: token yo‘q yoki muddati o‘tgan → 401 → `UnAuthorizedResponse`; ekranda “Sessiya tugadi” holati (yoki oyna) ko‘rinadi, sessiya foydalanuvchi “Qayta kirish” (OK) ni bosmaguncha qoladi; bosilganda tozalanadi va kirish ochiladi.
- [ ] Qiymatlar: `unread` `isRead = false` yozuvlar soniga teng; har bir tur o‘z ikonkasi, rangi va lokalizatsiyalangan sarlavha/matn bilan ko‘rinadi.
- [ ] Sahifalash: ro‘yxatni ochish aynan BITTA so‘rov (1-sahifa, `pageSize` = repository doimiysi) yuboradi; keyingi sahifa faqat oxiriga yaqinlashganda so‘raladi; pull-to-refresh 1-sahifani qayta yuklaydi va ro‘yxatni tiklaydi.
- [ ] Keshdan oldin: ekranni qayta ochganda kesh darhol ko‘rinadi (yuklanish miltillashisiz), keyin yangi ma’lumot almashtiradi; muvaffaqiyatsiz yangilash keshni saqlaydi va xato dialogini ko‘rsatadi.

### `NotificationsRepository.markRead` — POST `notifications/read`

- [ ] Muvaffaqiyat: one id and no id (all) → 200, the entries become read and the badge decreases bilan; tahlil qilingan model javobga mos keladi.
- [ ] Auth xatosi: token yo‘q yoki muddati o‘tgan → 401 → `UnAuthorizedResponse`; ekranda “Sessiya tugadi” holati (yoki oyna) ko‘rinadi, sessiya foydalanuvchi “Qayta kirish” (OK) ni bosmaguncha qoladi; bosilganda tozalanadi va kirish ochiladi.

## 2. Mobil/Web integratsiya testi

- [ ] Dashboard qo‘ng‘iroqchasidan oching; chiplarni almashtiring (Hammasi, O‘qilmagan N, Tekshiruv, Muddatlar, Xarajatlar), «O‘qildi» ni bosing (hammasini o‘qilgan qilish), qatorni bosing (o‘qilgan qiladi va tekshiruv → vazifalar tabi, xarajat → xarajatlar, so‘rov → mijozlar ni ochadi).
- [ ] Haqiqiy yoki emulyatsiya qilingan Android/iOS qurilmada `AppConfig.useMockData = true` bilan va yana jonli API bilan ishga tushiring.

## 3. UI test

- [ ] Kichik telefon (320 px) va planshet (768 px) kengligida toshib ketish yoki kesilish yo‘q; uzun nomlar va tarjima qilingan matnlar ko‘p nuqta bilan qisqartiriladi.
- [ ] Yorug‘ va qorong‘i mavzular to‘g‘ri o‘qiladi; profilda mavzuni almashtirish bu ekranni holatini yo‘qotmasdan qayta chizadi.
- [ ] O‘zbek lotin, o‘zbek kirill va rus tillari yetishmayotgan kalitlarsiz va maket buzilishisiz ko‘rinadi.
- [ ] Dizayn bu ekranning `Eco Tasks — mobile app` taxtasiga yorug‘ va qorong‘i mavzuda 1:1 mos keladi (o‘lchamlar, ranglar, radiuslar, ikonkalar).
- [ ] 1.14–1.20 taxtalar: ikkita tab (Hammasi / O‘qilmagan) sarlavha ostida yumaloq segment boshqaruvi sifatida (yumshoq fon, bitta ko‘tarilgan oq “thumb” va yashil yozuv) — segment bosilganda thumb unga taxminan 260 ms da siljiydi, yozuv ranglari silliq almashadi va ro‘yxat almashadi, 320 px da yozuvlar bir qatorda qoladi; har bir yozuv uchun chegarali karta: qalin sarlavha, o‘qilmaganda yashil vaqt va nuqta hamda ikki qatorli xabar; kartani bosish uni o‘qilgan qiladi va to‘liq xabarli oynani ochadi (yozuv ekranga ishora qilsa “Ochish” bilan); hech narsa o‘qilmagan bo‘lmasa panel’dagi belgilar amali xiralashadi; bo‘sh (hammasi / o‘qilmagan) va xato holatlari mos plitka va qayta urinish bilan.

## 4. Mantiqiy/biznes test

- [ ] Qo‘ng‘iroqcha nishoni va o‘qilmagan tab o‘qilgandan keyin sinxron qoladi; “hammasini o‘qilgan qilish” o‘qilmagan tabni darhol bo‘shatadi.

## 5. Yangi dizayn (1.10, 1.11 taxtalar; yuqoridagi eski taxta yozuvlari o‘rniga)

- [ ] 1.10 taxta: sarlavhada orqaga strelkasi, chapda “Bildirishnomalar” va “hammasini o‘qilgan qilish” belgisi (o‘qilmagani yo‘q bo‘lsa xira, bo‘sh ro‘yxatda umuman yo‘q). Yozuvlar 10 px oraliqdagi oq kartochkalar (18 px burchak, ingichka chegara): sarlavha (o‘qilmaganda qalin va yashil nuqtali), xabar (ko‘pi bilan ikki qator) va to‘liq sana (`24-noyabr 2026, 15:10`).
- [ ] Bosilganda yozuv O‘ZIDA o‘qilgan bo‘ladi (aylanish ham, qayta yuklash ham yo‘q), qo‘ng‘iroq nishonchasi ham yangilanadi.
- [ ] 1.11 taxta: tugagan ish (“Bajarildi” bo‘lgan vazifa, topshirilgan natija) va hech qayerga olib bormaydigan yozuvlar (kompaniya yangiligi) suzuvchi kartochkada ochiladi: sarlavha, sana, yopish tugmasi va to‘liq xabar; uzun xabar aylanadi. Vazifasi bo‘lsa, xabar bosilganda u ochiladi.
- [ ] Qolgan yozuvlar vazifasini darhol ochadi; vazifasiz mijoz so‘rovi mijozlar ro‘yxatini ochadi.
- [ ] Sana telefonning vaqt mintaqasida ko‘rsatiladi; mijoz ismi kelmagan buyurtma yozuvida faqat nomi turadi (bo‘sh «» yo‘q).
- [ ] Tugagan vazifa: “Vazifa bajarildi” / “ECO-… · [xodim] ishni yakunladi.”; bekor qilingani: “Vazifa bekor qilindi” / “ECO-… · [sabab]”; mijoz buyurtmasi: “Yangi buyurtma” / “ECO-… · [mijoz]: [nomi]. Xodim biriktiring.”
- [ ] Tugagan vazifa oynasida nomi, xodim raqamlarni kiritgan bo‘lsagina “va hisob-kitobni kiritdi”, so‘ng “Natijani tekshirib chiqing.” chiqadi.
- [ ] Xodim, sabab yoki mijoz ismi bo‘lmasa, vazifa nomi ko‘rinadi; bo‘sh joy qolmaydi.
