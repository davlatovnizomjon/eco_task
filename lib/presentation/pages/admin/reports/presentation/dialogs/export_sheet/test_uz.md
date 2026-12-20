# Hisobotni yuklab olish varaqasi (admin) — taxta 4.3

Sun’iy intellekt bajarishi uchun reja; foydalanuvchi so‘ramaguncha hech narsa ishga tushirilmaydi.

## 1. API test

### `ReportsRepository.downloadFile` — GET `reports/export-file/?kind=`

- [ ] `kind` = `staff`, `clients`, `finance`, `tasks` yoki `all` Excel fayl bilan 200 beradi (`PK` zip sarlavhasi, `spreadsheetml.sheet`); `all` to‘rttasini varaqlar qilib saqlaydi. Boshqa `kind` 400 beradi.
- [ ] Ishchi 403 oladi; `finance` va `all` uchun moliya ruxsati ham kerak.

## 2. Mobil/Veb integratsiya testi

- [ ] Qator o‘z aylanuvchi indikatori bilan faylni yuklaydi, keyin telefonning ulashish oynasi `.xlsx` bilan ochiladi (fayllarga saqlash, yuborish). Bir vaqtda bitta yuklash ishlaydi. Xatolikda xato toasti chiqadi.

## 3. UI test

- [ ] Yopish X li sarlavha, “Har biri butun davr uchun alohida Excel fayl…” izohi, bitta chegarali kartada to‘rt qator (belgi, nom, izoh, yuklash belgisi) va “Hammasini yuklab olish” tugmasi.

## 4. Mantiqiy/biznes test

- [ ] Varaqlarda xodimlar (ism, telefon, lavozim), mijozlar (ism, telefon, manzil), bajarilgan vazifalar narx, to‘langan, harajat va foyda bilan, hamda barcha vazifalar holati, narxi, sanasi, jamoasi va mijozi bilan bo‘ladi.
