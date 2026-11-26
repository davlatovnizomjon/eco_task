# Profilni tahrirlash (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] `PATCH auth/me/` `{full_name, phone}`; so‘rovdagi rol yoki tasdiq maydoni e’tiborsiz qoladi (javobda `is_verified` o‘zgarmaydi).
- [ ] Noto‘g‘ri telefon so‘rovdan oldin rad etiladi.

## 2. Mobil/Web integratsiya testi

- [ ] Menyu → Profil: avatar, Ism va Telefon raqam hisobdan to‘ldirilgan; bo‘sh ism yoki to‘liq bo‘lmagan telefon bilan “Saqlash” maydon xatosini ko‘rsatadi va hech narsa yubormaydi.
- [ ] To‘g‘ri saqlash tugmani aylantiradi, sahifani yopadi va menyu hamda sarlavhada yangi ism va telefon ko‘rinadi.

## 3. UI testi

- [ ] Joylashuv: 96 px avatar va uning pastki o‘ng burchagida 34 px yashil kamera belgisi (faqat chizilgan — rasmni o‘zgartirish hali yo‘q), “Ism” va “Telefon raqam” maydonlari 14 px oraliqda, 52 px “Saqlash” tugmasi pastda mahkamlangan (chetdan 34 px, klaviatura ochiqda uning ustida).
- [ ] Klaviatura ochiq bo‘lganda 320 px da toshmaydi; ikkala mavzu to‘g‘ri.
