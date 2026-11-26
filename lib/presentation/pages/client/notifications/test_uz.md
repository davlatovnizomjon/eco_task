# Bildirishnomalar (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] `GET notifications/` (sahifalangan) va `POST notifications/read/`; `task.created`, `task.confirmed`, `profile.verified` turlari uchta yozuvga mos.
- [ ] Auth xatosi → 401 → kirish; yuklash xatosida qayta urinish holati.

## 2. Mobil/Web integratsiya testi

- [ ] Menyu → Bildirishnomalar: yozuvlarda belgi, sarlavha va vaqt, matn va o‘qilmagan nuqta; tekshiruv tugmasi hammasini o‘qilgan qiladi va menyu nishonchasi 0 bo‘ladi.
- [ ] Yozuvga bosilsa oyna ochiladi va o‘qilgan bo‘ladi; buyurtma yozuvida “Buyurtmaga o‘tish”; “Profil tasdiqlandi” da “Buyurtma berish”.
- [ ] Buyurtma yaratilsa “Buyurtma yaratildi”; xodim tasdiqlasa “Buyurtma tasdiqlandi”; profil tasdiqlansa “Profil tasdiqlandi” qo‘shiladi.
- [ ] Bo‘sh ro‘yxatda “Hozircha xabar yo‘q”.

## 3. UI testi

- [ ] 320 px da toshmaydi; ikkala mavzu to‘g‘ri.
