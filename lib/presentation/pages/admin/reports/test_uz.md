# Hisobotlar (admin hisobot tabi)

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

### `ReportsRepository.getReport` — GET `reports?period=`

- [ ] Muvaffaqiyat: 200, `counts`, `overdue`, `weekly`, `people` bilan; reyting ekrani (shu feature’ning bloc’i) ishlatadi.
- [ ] Auth xatosi: token yo‘q yoki muddati o‘tgan → 401 → `UnAuthorizedResponse`; sessiya tozalanadi.
- [ ] Avval kesh: qayta ochganda keshdagi hisobot darhol, keyin yangisi ko‘rinadi.

(Oltita statistika ekrani o‘z rejasiga ega: `presentation/screens/stats/test.md`.)

## 2. Mobil/Web integratsiya testi

- [ ] Tab — hisobot sahifasi (taxtalar 4.1–4.5): daromad kartasi, vazifalar taqsimoti va oylik diagramma; raqamlari `overview/test.md`da, yuklab olish varaqasi `presentation/dialogs/export_sheet/test.md`da. “Bajarilmagan vazifalar narxi” qatori vazifalar tabini ochadi.
- [ ] Eski oltita statistika kartasiga tabdan endi o‘tib bo‘lmaydi (ularning ekranlari `presentation/screens/stats`da qoladi).

## 3. UI test

- [ ] Taxta 4.1: yuklab olish tugmali katta “Hisobot” sarlavhasi, gradientli daromad kartasi (summa, valyuta belgisi, foyda va harajat kartalari), “Vazifalar” kartasi va suzuvchi tab paneli ustidagi qolgan joyni egallagan diagramma. Taxta 4.2: so‘m ko‘rinishida summalar `612,4 mln` kabi.
- [ ] 320 px da toshib ketmaydi; yorug‘ va qorong‘i mavzu; uz, ru va en da kalit yetishmaydi.

## 4. Mantiqiy/biznes test

- [ ] Reyting ekrani hamon raqamlarini shu bo‘limning `ReportsBloc`i orqali yuklaydi.
