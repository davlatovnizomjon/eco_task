# Profilni tahrirlash (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] `PATCH auth/me/` `{full_name, phone}`; so‘rovdagi rol yoki tasdiq maydoni e’tiborsiz qoladi (javobda `is_verified` o‘zgarmaydi).
- [ ] Noto‘g‘ri telefon so‘rovdan oldin rad etiladi.

## 2. Mobil/Web integratsiya testi

- [ ] Menyu → Profil: avatar, Ism va Telefon raqam hisobdan to‘ldirilgan; “Saqlash” boshida o‘chiq.
- [ ] To‘g‘ri saqlash tugmani aylantiradi, sahifani bir marta yopadi (forma qayta ochilmaydi) va menyu hamda sarlavhada yangi ism va telefon ko‘rinadi.

## 3. UI testi

- [ ] Joylashuv: 96 px avatar va uning pastki o‘ng burchagida 34 px yashil kamera belgisi, “Ism” va “Telefon raqam” maydonlari 14 px oraliqda, 52 px “Saqlash” tugmasi pastda mahkamlangan: iOS’da ekran chetidan 32 px, Android’da tizim navigatsiya panelidan 32 px, klaviatura ochiqda undan 32 px tepada. Sahifani barmoq bilan surib bo‘lmaydi.
- [ ] Klaviatura ochiq bo‘lganda 320 px da toshmaydi; ikkala mavzu to‘g‘ri.
- [ ] Orqaga chevroni bosilganda dumaloq splash va highlight ko‘rinadi, so‘ng oldingi ekranga qaytadi.
- [ ] “+998” telefon maydoni ichidagi o‘zgarmas prefiks: uni belgilab yoki o‘chirib bo‘lmaydi, faqat undan keyingi 9 raqam yoziladi (`90 123 45 67`); `+998901234567` qo‘yilsa kod bitta qoladi; saqlashda `+998…` yuboriladi.
- [ ] Telefon maydoni: qalin “+998”, ingichka ajratuvchi chiziq, so‘ng raqam (placeholder `90 123 45 67`); ism placeholderi “Masalan: Dilshod”.
- [ ] Saqlash paytida tugma yashil qoladi va faqat spinner ko‘rinadi; ikkinchi bosish hech narsa qilmaydi.
- [ ] Avatar faqat SAQLANGAN ma’lumotni ko‘rsatadi: ism maydoniga yozish yoki o‘chirish “Saqlash” bosilguncha harf va rangni o‘zgartirmaydi; saqlangan ismi yo‘q akkauntda odam belgisi.
- [ ] App bar sarlavhasi “Profilni tahrirlash”.
- [ ] Kamera belgisi va avatar splash/hover highlight ko‘rsatadi va to‘g‘ridan-to‘g‘ri galereyani ochadi (kamera / galereya tanlovi yo‘q); bekor qilinsa hech narsa o‘zgarmaydi.
- [ ] Tanlangan rasm darhol yuklanadi (`POST files/`, so‘ng `avatar_id` bilan `PATCH auth/me/`; javobdagi `avatar_url` to‘liq ochiq manzil `…/api/v1/avatars/<tasodifiy>.jpg`, tokensiz yuklanadi, `GET files/` ketmaydi): avatar ustida spinner, so‘ng rasm shu yerda, bosh sahifa sarlavhasida va menyuda ko‘rinadi; yozilgan ism va telefon “Saqlash” bosilguncha saqlanmaydi.
- [ ] Yuklash xatosi yoki galereyaga ruxsat berilmasligi xato toastini ko‘rsatadi va eski rasm qoladi.
- [ ] Avatar (umumiy `UserAvatar` / `EditableAvatar`): rang ismning birinchi harfiga qarab (`G M S Z` yashil, `A H N T O‘` jigarrang, `B I O U G‘` ko‘k, `D J P V Sh` olcha, `E K Q X Ch` zaytun, `F L R Y Ng` binafsha) va hamma ekranda bir xil; ikkita oq bosh harf (bitta so‘zda bitta); rasm butun aylanani egallaydi, yuklanayotganda shimmer, yuklanmasa harflar; ism yo‘q bo‘lsa odam belgisi; guruhda uchtagacha ustma-ust, keyin “+N”.
- [ ] Rasmlar diskda keshlanadi (`cached_network_image`): ekran yoki ilova qayta ochilsa ko‘rilgan rasm qayta yuklanmaydi; chiqishdan keyin maxfiy rasmlar keshi bo‘sh.
- [ ] “Saqlash” faqat saqlangan ma’lumotdan farq bo‘lsa VA ismda kamida bitta belgi bo‘lsa VA telefonda 9 ta raqamning hammasi bo‘lsa yoqiladi; aks holda kulrang fonli, kulrang yozuvli va bosilmaydi: hech narsa o‘zgarmagan, ism bo‘sh (yoki faqat probel), 8 ta yoki kam raqam. Bir harfli ism tugmani yoqadi. Faqat rasmni almashtirish yoqmaydi. Noto‘g‘ri ma’lumot bilan bosib bo‘lmagani uchun bu formada qizil xato yozuvlari endi chiqmaydi.
- [ ] Server 3 belgidan qisqa ismni qabul qilmaydi (`PATCH auth/me/` → 400 `name_too_short`): 1–2 harfda tugma yoqiq bo‘ladi, bosilganda “Ism kamida 3 ta harfdan iborat bo‘lishi kerak.” xato toasti chiqadi (dialog emas); hech narsa saqlanmaydi. Rasm yuklash ism yubormaydi.
- [ ] Muvaffaqiyatli saqlash sahifani yopadi va tepada yashil “O‘zgarishlar saqlandi” toastini ko‘rsatadi; xato bo‘lsa faqat xato toasti chiqadi va sahifa ochiq qoladi.
