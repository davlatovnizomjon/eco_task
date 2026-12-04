# E’lon yuborish formasi (admin) — taxta 5.9

Sun’iy intellekt bajarishi uchun reja; foydalanuvchi so‘ramaguncha hech narsa ishga tushirilmaydi.

## 1. API test

### `CompanyRepository.announce` — POST `notifications/announce/`

- [ ] `{audience: all|workers|managers|clients, title, body}` `{recipients: N}` qaytaradi; har bir odam sarlavha va matnli `promo` bildirishnoma (va push) oladi. Faqat ega (boshqalarga 403); noma’lum auditoriya 400.

## 2. Mobil/Web integratsiya testi

- [ ] “Yuborish” yuboradi, “E’lon yuborildi: N kishi” toastini ko‘rsatadi va yopiladi; qabul qiluvchilar uni bildirishnomalar ro‘yxatida ko‘radi.

## 3. UI test

- [ ] Bittasi tanlangan “Kimga” tugmalari (Hammaga, Xodimlarga, Menejerlarga, Mijozlarga), sarlavha maydoni, matn maydoni va pastdan 34 px balandlikdagi “Yuborish”; ikkala maydon to‘lmaguncha tugma kulrang, yuborilayotganda aylanadi.

## 4. Mantiqiy/biznes test

- [ ] Yuboruvchi o‘z e’lonini olmaydi; faol bo‘lmagan hisoblarga bormaydi.
