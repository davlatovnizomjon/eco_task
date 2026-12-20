# Hisob formasi (admin) — taxtalar 5.4–5.7, 5.14, 5.16, 5.5, 5.15

Sun’iy intellekt bajarishi uchun reja; foydalanuvchi so‘ramaguncha hech narsa ishga tushirilmaydi.

## 1. API test

- [ ] Ochish: `POST users/` — `username` (telefon raqamlari), yaratilgan `password`, `role` (WORKER yoki ASSISTANT; mijoz uchun CLIENT), `full_name` (ism + familiya), `phone`, `specialty` (xodim; Bog‘bon, Haydovchi, Ishchi, Elektrik, Santexnik, Payvandchi dan biri; boshqa qiymat 400) yoki `address` (mijoz).
- [ ] Tahrirlash: `GET users/{id}/`, keyin o‘zgargan maydonlar bilan `PATCH users/{id}/` (xodim ishchi va menejer o‘rtasida almashishi mumkin). O‘chirish: `DELETE users/{id}/` `deleted` yoki `deactivated` qaytaradi.

## 2. Mobil/Web integratsiya testi

- [ ] Yangi hisob loginini (telefon raqamlari) va vaqtinchalik parolini dialogda ko‘rsatadi, keyin forma yopiladi va ro‘yxat yangilanadi. “Saqlash” yopadi va yangilaydi. “O‘chirish” avval so‘raydi (“Xodimni o‘chirasizmi?” / “Mijozni o‘chirasizmi?”), keyin o‘chiradi va yopadi.

## 3. UI test

- [ ] Xodim formasi: avatar, Ism, Familiya, Telefon raqam (+998 prefiksi, ochilganda “Shu raqam orqali ilovaga kiradi.” izohi), “Lavozim” segmenti (Xodim / Menejer) va yopish X li, oltita radio qatorli varaqa ochadigan “Mutaxassislik”. Mijoz formasi: shu ism va telefon maydonlari hamda “Manzil”. Tugmalar pastdan 34 px balandlikda: “Qo‘shish”, tahrirlashda “Saqlash” va uning ostida qizil “O‘chirish”.
- [ ] Birinchi yuborishgacha hech narsa qizil emas; keyin birinchi noto‘g‘ri maydon xabari xato toastida chiqadi va maydon qizaradi.

## 4. Mantiqiy/biznes test

- [ ] Hisob rasmini bu yerdan o‘zgartirib bo‘lmaydi (backend faqat odamning o‘z rasmini o‘zgartirishiga ruxsat beradi).
