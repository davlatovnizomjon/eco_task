# Auth (kirish) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

### `SupportRepository.getContact` — GET `support/`

- [ ] Muvaffaqiyat: `{phone, telegram}` → `SupportContact`; Telegram nomi `@` bilan qoladi.
- [ ] Kiritilmagan: 404 `support_not_found` → `SupportContact.none` (xato emas, bo‘sh holat).
- [ ] Xato: ulanish yo‘q / 5xx → turlangan `ScreenResponse` ko‘tariladi va oyna qayta urinish panelini ko‘rsatadi.
- [ ] Mock/live mosligi: `MockDioClient` `support/` ga `AppConfig.supportPhone` / `AppConfig.telegramBot` bilan javob beradi; `BackendDioClient` uni to‘g‘ridan-to‘g‘ri o‘tkazadi.

### `SessionRepository.login` — POST `auth/login`

- [ ] Muvaffaqiyat: har bir demo hisobning (`jamshid`, `malika`, `boris`, `gulnora`, parol `1234`) `{login, password}` → 200, `{token, user}` va mos `role` bilan; tahlil qilingan model javobga mos keladi.
- [ ] Noto‘g‘ri ma’lumot: noma’lum login yoki noto‘g‘ri parol → 401 → `MessageErrorResponse(statusCode: 401)` (`UnAuthorizedResponse` emas); sessiya tozalanmaydi.
- [ ] Cheklov: jonli APIning `429` javobi formani backend aytgan `retry_after` soniyaga bloklaydi (aytilmasa 5 daqiqaga).
- [ ] Parametr xatosi: bo‘sh `login` yoki `password` hech qanday so‘rovsiz mahalliy rad etiladi (amber toast, qizil maydonlar).
- [ ] Qiymatlar: `user.role` bosh ekranni belgilaydi: owner (admin) → pastki tabli admin shell, assistant (menejer) / worker → o‘z chap menyu shelllari, client → Telegram-bot xabari.
- [ ] Mock/jonli tenglik: bir xil chaqiruvlar `MockDioClient` va jonli API (`AppConfig.useMockData`) bilan o‘tadi; modellar va xato shakllari bir xil.

## 2. Mobil/Web integratsiya testi

- [ ] To‘rtala rol sifatida kiring, to‘g‘ri bosh ekranga tushing va ilova to‘liq qayta ochilganda sessiya saqlanib qolsin (xavfsiz xotira): access va refresh tokenlar hamda rol tiklanadi, ilova to‘g‘ridan-to‘g‘ri rolning o‘z bosh ekranini (admin, menejer, xodim, mijoz) ochadi, muddati o‘tgan access token esa refresh token bilan jimgina yangilanadi. Keychain/Keystore xatosi debug build’da konsolga chiqadi (`SecureStore: … failed`) va debug build preferences’dagi nusxani saqlaydi; release build hech qachon bunday qilmaydi. Chiqishda ikkala nusxa ham tozalanadi.
- [ ] Profildan chiqing, so‘ng boshqa rol bilan eskirgan ma’lumotsiz kiring (keshlar tozalangan).
- [ ] Sarlavhada faqat brend bor (yordam tugmasi yo‘q). Dispetcher oynasiga kirish ekranidan endi o‘tib bo‘lmaydi: u texnik ishlar ekranidagi «Dispetcher bilan bog‘lanish» tugmasidan ochiladi (`public/update_gate`); kontaktlar `GET support/` dan yuklanadi (avval spinner, javob tez kelsa ham kamida 0,6 soniya ko‘rinadi), qo‘ng‘iroq qatori raqamni terishni (`tel:`), Telegram qatori `https://t.me/<nom>` ni ochadi; qurilma ocholmasa qiymat nusxalanadi va qator ikki soniya «Nusxalandi» ni ko‘rsatadi. Oyna `2.4 Dispetcher` maketiga mos: yuqori o‘ngda yopish tugmasi, yumaloq quloqchin belgisi, sarlavha va ish vaqti gapi, chevronli 56 px qatorlar. Kontakt kiritilmagan bo‘lsa (404 yoki ikkala qiymat bo‘sh) — bo‘sh holat paneli; tarmoq/server xatosida — «Yuklab bo‘lmadi» va ishlaydigan «Qayta urinish»; kontaktlar ilova ishlagan davrda bir marta yuklanadi: oyna qayta ochilganda ular darhol, spinner va so‘rovsiz ko‘rinadi; bo‘sh javob yoki xato eslab qolinmaydi, keyingi ochilishda yana so‘raladi. Til tugmasi popupni ochadi; tilni tanlash ilovani darhol almashtiradi: kirish ekranidagi barcha matnlar (sarlavha, izoh, maydon yorliqlari va maslahatlari, tugma, shartlar satri) ekrandan chiqmasdan yangi tilda qayta o‘qiladi va tugma uning bayrog‘i hamda kodini ko‘rsatadi.
- [ ] Pastdagi foydalanish shartlari va maxfiylik havolalari backendning veb-sahifalarini (`<API_HOST>/legal/terms/` va `<API_HOST>/legal/privacy/`) tizim brauzerida (Safari / Chrome; veb’da yangi tab), ilovadan tashqarida ochadi. Har bir sahifa o‘zbekcha, brend qatori, ikki bo‘limli almashtirgich (Foydalanish shartlari / Maxfiylik siyosati) va raqamlangan bo‘limlarga ega, qurilmaning yorug‘/qorong‘i rejimiga mos keladi va 360 px kenglikda gorizontal aylantirishsiz sig‘adi. Sahifani ochib bo‘lmasa (brauzer yo‘q, noto‘g‘ri URL) tepada «Yuklab bo‘lmadi» toast chiqadi; backend o‘chiq bo‘lsa brauzer o‘zining xato sahifasini ko‘rsatadi. Mock rejimida ham sahifalar `API_HOST` dagi backendni talab qiladi.
- [ ] Haqiqiy yoki emulyatsiya qilingan Android/iOS qurilmada `AppConfig.useMockData = true` bilan va yana jonli API bilan ishga tushiring.

## 3. UI test

- [ ] Kichik telefon (320 px) va planshet (768 px) kengligida toshib ketish yoki kesilish yo‘q; uzun nomlar va tarjima qilingan matnlar ko‘p nuqta bilan qisqartiriladi.
- [ ] Yorug‘ va qorong‘i mavzular to‘g‘ri o‘qiladi; profilda mavzuni almashtirish bu ekranni holatini yo‘qotmasdan qayta chizadi.
- [ ] O‘zbek lotin, o‘zbek kirill va rus tillari yetishmayotgan kalitlarsiz va maket buzilishisiz ko‘rinadi.
- [ ] Dizayn bu ekranning `Eco Tasks — mobile app` taxtasiga yorug‘ va qorong‘i mavzuda 1:1 mos keladi (o‘lchamlar, ranglar, radiuslar, ikonkalar).
- [ ] Birinchi yuborishdan oldin hech narsa qizil emas; bo‘sh maydon bilan yuborish amber «Login va parolni kiriting / Kirish uchun ikkala maydonni to‘ldiring.» toastini chiqaradi va har bir bo‘sh maydonni qizil qiladi (maydonlar tagida matn yo‘q, `2.1` maketidagidek); maydonni tuzatish qizillikni darhol olib tashlaydi. Qizil chegara/belgi asta paydo bo‘ladi va tozalanganda silliq qaytadi; fokusda yashil chegara va halo asta paydo bo‘ladi va so‘nadi. Sarlavha «Kirish», uning tagida «Sizga berilgan login va parolni kiriting».
- [ ] Noto‘g‘ri ma’lumot qizil toastni backendning o‘z sarlavhasi va matni bilan (ilova urinishlarni o‘zi sanamaydi) va ikkala maydon qizil holda ko‘rsatadi; keyingi tahrir qizil maydonlarni tozalaydi.
- [ ] Kirish davomida tugma spinner va «Kirilmoqda…» ni ko‘rsatadi; toastlar umumiy `showTopToast` orqali ko‘rsatiladi (`public/toast/test_uz.md` ga qarang).
- [ ] Parol ko‘zi yashirishni almashtiradi; mock rejimida demo-hisob chiplari login va parolni to‘ldiradi; shartlar qatori klaviatura yopiqda pastda turadi, ochiqda esa siljiydi.

## 4. Mantiqiy/biznes test

- [ ] Backendning blok javobi (`429`, `LOGIN_MAX_ATTEMPTS` marta xatodan keyin) kirishni `retry_after` soniyaga (`LOGIN_LOCK_SECONDS`) bloklaydi: toast ham, alohida ekran ham yo‘q — forma qoladi va `2.3` maketidagidek parol maydoni ostida qulf belgili amber banner chiqadi («Siz vaqtincha bloklangansiz. mm:ss dan keyin qayta urinib ko‘ring.», vaqt qalin va jonli sanaydi), «Kirish» tugmasi o‘chirilgan bo‘ladi; maydonlarni tahrirlash mumkin. Sanoq tugagach banner yo‘qoladi, tugma ishlaydi va urinishlar 5 ga qaytadi.
- [ ] Blok ilovani yopganda ham saqlanadi: kirishni bloklang, masalan 3:00 qolganda ilovani yoping, 1 daqiqadan keyin qayta oching → banner taxminan 2:00 ni ko‘rsatadi va sanashda davom etadi; vaqti tugagandan keyin ochilsa — banner yo‘q va kirish ishlaydi. Saqlangan tugash vaqti o‘tgach o‘chiriladi. (Blok qurilma bo‘yicha saqlanadi, login bo‘yicha emas.)
- [ ] Login katta-kichik harfga sezgir emas va bo‘shliqlardan tozalanadi; parol sezgir.
