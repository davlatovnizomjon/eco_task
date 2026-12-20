# Buyurtma chati (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] Buyurtma chati uchun `GET conversations/`, REST tarix va jonli soket `/ws/chat/<id>/`; soket uzilsa yuborish REST ga o‘tadi.
- [ ] Mijoz faqat o‘z buyurtmasining chatiga kira oladi.

## 2. Mobil/Web integratsiya testi

- [ ] Buyurtma sahifasi → Chat (faqat Jarayonda): yuqorida faqat orqaga tugmasi, “Chat” va buyurtma kodi — mas’ul avatarlari yo‘q (ular buyurtma sahifasida).
- [ ] Xabar yuborilganda o‘ngda darhol (optimistik) belgi bilan ko‘rinadi; xodim javobi chapda muallif ismi bilan chiqadi.
- [ ] Qisqich rasm qo‘shadi; yuborish tugmasi faqat matn bo‘lganda faol.
- [ ] Bo‘sh chatda “Hozircha xabar yo‘q”; yuklanayotganda skelet qatorlar; oflaynda tepada ogohlantirish.

## 3. UI testi

- [ ] Klaviatura ochiq bo‘lganda 320 px da toshmaydi; ikkala mavzu to‘g‘ri.
- [ ] Chat ochilganda 6.7 taxtadagi shimmer chiqadi (pastda kun yozuvi va oltita pufakcha, meniki o‘ngda, boshqalarniki chapda; sarlavha va yozish paneli joyida) va birinchi ulanish paytida to‘q sariq “Aloqa uzildi” yozuvi ko‘rinmaydi; u faqat aloqa haqiqatan uzilganda chiqadi.
- [ ] Yozish paneli: tik turgan qisqich, maydon va dumaloq yuborish tugmasi (samolyotcha o‘ngga qaragan, markazda) bir xil balandlikda, bir qatorda.
