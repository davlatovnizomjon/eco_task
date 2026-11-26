# Arxiv (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] `GET tasks?status=done,fail,canc&sort=created` (o‘z `ArchiveBloc` i); 1-sahifa BITTA so‘rov; keyingisi faqat oxiriga yaqinlashganda.
- [ ] Auth xatosi → 401 → kirish; mijoz faqat o‘z buyurtmalarini oladi.
- [ ] Avval kesh: qayta ochilganda kartalar darhol, so‘ng yangisi.

## 2. Mobil/Web integratsiya testi

- [ ] Menyu → Arxiv: yopilgan buyurtmalar yangisi birinchi, “Arxiv” sarlavhasi ostida; yuklanayotganda skelet kartalar.
- [ ] Bo‘sh arxivda “Arxiv bo‘sh”; birinchi yuklash xatosida turiga mos xato holati va qayta urinish tugmasi.
- [ ] Bosilsa buyurtma ochiladi (menyusida tahrirlash va bekor qilish yo‘q); tortib yangilash yangi 1-sahifa kelguncha eski kartalarni ko‘rsatib turadi.

## 3. UI testi

- [ ] 320 px da toshmaydi; ikkala mavzu to‘g‘ri; rang: Bajarildi yashil, Bekor qilindi qizil.
