# Buyurtma kartochkasi (mijoz) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] Kartochka sof widget (so‘rovsiz); undan foydalanadigan ro‘yxatlar `main/.../main_orders` va `archive`, buyurtma sahifasi `task_detail`, forma `task_form` rejalarida.

## 2. Mobil/Web integratsiya testi

- [ ] Kartochka (umumiy `TaskCard`, hamma rol uchun bir xil): chap chetda rangli chiziq, kod (`ECO-2042`), holat belgisi, BIR qatorli sarlavha, bir qatorli to‘liq manzil (“…” bilan qisqaradi), sana va chiziq ostida “Narxi” narx bilan, narx kelishilmagan bo‘lsa kulrang “Kelishilmagan”; qator faqat pulni ko‘rishga ruxsat yo‘q bo‘lsa chiqmaydi (server `agreed_value` yubormaydi).
- [ ] Rang: Yangi kulrang, Jarayonda ko‘k, Bajarildi yashil, Bekor qilindi qizil.

## 3. UI testi

- [ ] Juda uzun sarlavha ikki qatordan keyin ko‘p nuqta bilan kesiladi; 320 px da toshmaydi; ikkala mavzu to‘g‘ri; skelet kartochka bilan bir xil ramkada, narx qatori bilan.
