# Hisobot raqamlari (admin) — taxtalar 4.1, 4.2, 4.4, 4.5

Sun’iy intellekt bajarishi uchun reja; foydalanuvchi so‘ramaguncha hech narsa ishga tushirilmaydi.

## 1. API test

### `ReportsRepository.getOverview` — GET `reports/overview/?currency=&year=`

- [ ] 200: `currency`, `income`, `expense`, `profit` (= income − expense), `tasks {total, done, active, canceled}` (total — uchalasining yig‘indisi), `unfinished_value`, `year`, `first_year`, `current_year`, `monthly` (12 ta son).
- [ ] Pul faqat so‘ralgan valyutada yig‘iladi (daromad va harajat uchun `finish_currency`, bajarilmagan narx uchun `currency`); noma’lum valyuta 400 beradi.
- [ ] Ishchi yoki moliya ruxsati yo‘q rol 403 oladi.

## 2. Mobil/Veb integratsiya testi

- [ ] Tab dollarda ochiladi; valyuta belgisini bossangiz so‘m yuklanadi va orqaga; yil o‘qlari diagrammani qayta yuklaydi. Oldingi yil o‘qi `first_year`da, keyingisi `current_year`da to‘xtaydi.
- [ ] Avval kesh: qayta ochganda shu valyuta va yilning oxirgi javobi darrov ko‘rinadi, keyin yangisi; xatolikda ekrandagisi qoladi.

## 3. UI test

- [ ] Yuklanishda har bir raqam va ustun o‘rnida yaltiroq blok; yuklab olish tugmasi xira. Ma’lumot bo‘lmasa nollar, kulrang chiziq va “Hali bajarilgan vazifalar yo‘q”.
- [ ] Ko‘rsatadigani yo‘q holatda xatolik qayta urinish ekrani chiqadi.

## 4. Mantiqiy/biznes test

- [ ] `active` = yangi + kutilayotgan + jarayondagi; `canceled` = bekor qilingan + bajarilmagan. “Bajarilmagan vazifalar narxi” tugallanmagan va bekor qilinmagan vazifalarning kelishilgan narxlari yig‘indisi.
- [ ] Endi tanlanmagan valyuta yoki yil uchun kech kelgan javob tashlab yuboriladi.
