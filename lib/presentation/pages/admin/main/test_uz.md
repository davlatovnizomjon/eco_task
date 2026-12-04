# Admin UI (pastki tab paneli) — Test rejasi

AI bajarishi uchun reja; foydalanuvchi so‘ramaguncha bu yerda hech narsa ishga tushirilmaydi.

## 1. API Test

- [ ] O‘z endpointlari yo‘q: bo‘limlar o‘z funksiyalarining repositorylaridan foydalanadi; ularning rejalariga qarang.
- [ ] Auth xatosi: istalgan bo‘limda muddati o‘tgan token → 401 → sessiya tozalanadi va router kirish ekraniga qaytaradi.

## 2. Mobil/Web integratsiya testi

- [ ] `jamshid` (admin) sifatida kiring: suzuvchi pastki panelda Asosiy, Vazifalar, Chat, Hisobot va Sozlamalar ko‘rinadi.
- [ ] Haqiqiy yoki emulyatsiya qilingan Android/iOS qurilmada `AppConfig.useMockData = true` bilan va yana jonli API bilan ishga tushiring.

## 3. UI test

- [ ] Panel yon tomonlardan 12 px masofada va tizim imo-ishora zonasi ustida suzuvchi yumaloq kapsula; tanlangan oddiy tabda tuslangan kapsula bor va tab almashganda taxminan 280 ms da yangi tabga siljiydi, ikonka va yozuv ranglari silliq almashadi; tab ilovaning boshqa joyidan almashtirilganda ham siljiydi.
- [ ] Chat katagi — asosiy (yashil) rangli yumaloq aylana, ichida oq chat belgisi, yozuvsiz; aylana atrofida oq yoki tuslangan joy ko‘rinmaydi; qizil o‘qilmagan nishon aylananing yuqori o‘ng burchagida turadi. Boshqa tablar o‘z yorlig‘ini ko‘rsatadi, nishonsiz.
- [ ] Kichik telefon (320 px) va planshet (768 px) kengligida toshib ketish yoki kesilish yo‘q; beshta element teng kenglikda qoladi.
- [ ] Yorug‘ va qorong‘i mavzular to‘g‘ri o‘qiladi; o‘zbek lotin, o‘zbek kirill va rus tillari yetishmayotgan kalitlarsiz ko‘rinadi.

## 4. Mantiqiy/biznes test

- [ ] Tablar almashganda bo‘lim holati saqlanadi (`IndexedStack`); boshqa barcha ekranlar shell ustida Orqaga belgisi bilan ochiladi.
- [ ] Istalgan ekran `homeTab` orqali tanlangan tabni almashtira oladi (0 asosiy, 1 vazifa, 2 chat, 3 hisobot, 4 profil).
- [ ] Profildan chiqish tasdiq so‘raydi, sessiyani tozalaydi va tanlangan tabni asosiyga qaytaradi.

## 5. Yon menyu (1.7, 1.11)

- [ ] Bosh sahifadagi avatar menyuni ochadi: ism, telefon, “Admin”, “Profilni tahrirlash”, “Til” (til varaqasi), “Chiqish” (tasdiq so‘raydi).
- [ ] 1.1 taxta: pastki panelda Asosiy, Vazifalar, Chat, Hisobot, Sozlamalar; Chat — o‘qilmagan nishonli yumaloq yashil katak, oxirgi tabda tishli g‘ildirak belgisi.
- [ ] Yon menyu mijozdagidek ko‘rinadi: sarlavha (avatar, ism, telefon, “Admin” belgisi), tusli katak va strelkali 56 px “Profilni tahrirlash” qatori, pastda qizil “Chiqish”; uning ostida “Til” qatori (globus belgisi, joriy til nomi) O‘zbekcha / Русский / English varaqasini ochadi; tanlansa butun ilova bir zumda almashadi va saqlanadi. Qator bosilganda inkwell chiqadi; ochilgan ekran ortida menyu ochiq qoladi.
- [ ] Taxta 1.1: pastki panel yumaloq suzuvchi kapsula (`FloatingTabBar`); Chat katagi o‘qilmagan nishonli yashil aylana. Bosh sahifa sarlavhasida avatar, salomlashuv, qo‘ng‘iroqcha va menyu tugmasi bor; avatar ham, menyu tugmasi ham yon menyuni ochadi.
