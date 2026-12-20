# Pitomnik menyusi
BTN_ADD_PRODUCT = "🌸 Gul joylash"
BTN_MY_PRODUCTS = "📋 Mening e'lonlarim"
BTN_PROFILE = "👤 Profilim"
BTN_HELP = "❓ Yordam"
BTN_CANCEL = "✖️ Bekor qilish"

# Administrator menyusi
BTN_ADMIN_NURSERIES = "🏡 Pitomniklar"
BTN_ADMIN_PRODUCTS = "📰 E'lonlar"
BTN_ADMIN_USERS = "👥 Foydalanuvchilar"
BTN_ADMIN_STATS = "📊 Statistika"
BTN_ADMIN_SETTINGS = "⚙️ Sozlamalar"
BTN_MAIN_MENU = "🏠 Asosiy menyu"
BTN_ADMIN_PANEL = "🛠 Admin panel"

# Ro'yxatdan o'tish
BTN_SEND_PHONE = "📞 Telefon raqamni yuborish"
BTN_SEND_LOCATION = "📍 Lokatsiyani yuborish"
BTN_SKIP = "⏭ O'tkazib yuborish"

BTN_PICK_CHANNEL = "📢 Kanalni tanlash"

MENU_BUTTONS = frozenset({
    BTN_ADD_PRODUCT, BTN_MY_PRODUCTS, BTN_PROFILE, BTN_HELP, BTN_CANCEL,
    BTN_ADMIN_NURSERIES, BTN_ADMIN_PRODUCTS, BTN_ADMIN_USERS, BTN_ADMIN_STATS,
    BTN_ADMIN_SETTINGS, BTN_MAIN_MENU, BTN_PICK_CHANNEL, BTN_ADMIN_PANEL,
})

WELCOME_NEW = (
    "Assalomu alaykum! Bu bot orqali pitomniklar gul e'lonlarini kanalga joylaydi.\n\n"
    "Avval ro'yxatdan o'tamiz. Ma'lumotlaringiz kanalda ko'rsatilmaydi."
)
WELCOME_BACK = "Xush kelibsiz, <b>{name}</b>! Menyudan kerakli bo'limni tanlang."
NEED_REGISTRATION = "Avval ro'yxatdan o'ting: /start"
BLOCKED = "Hisobingiz administrator tomonidan bloklangan. Yangi e'lon joylay olmaysiz."
CANCELLED = "Amal bekor qilindi."
UNKNOWN = "Iltimos, menyudan kerakli bo'limni tanlang."
SEND_TEXT = "Iltimos, matn ko'rinishida yuboring."

HELP = (
    "<b>Yordam</b>\n\n"
    "<b>Gul joylash</b> — rasm, nom, tavsif va narxni ketma-ket yuborasiz, "
    "ko'rib chiqib tasdiqlaysiz.\n"
    "<b>Mening e'lonlarim</b> — e'lonlaringizni ko'rish, tahrirlash va o'chirish.\n"
    "<b>Profilim</b> — pitomnik ma'lumotlarini ko'rish va yangilash.\n"
    "E'lon joylash paytida pastda faqat <b>Bekor qilish</b> tugmasi turadi — "
    "u jarayonni to'xtatadi va menyuga qaytaradi.\n\n"
    "Kanal postida faqat gul rasmi, nomi, tavsifi va narxi ko'rsatiladi. "
    "Pitomnik nomi, telefon, manzil va lokatsiyangiz kanalga chiqmaydi."
)

# Ro'yxatdan o'tish
REG_ASK_NAME = "Pitomnik (yoki savdo nuqtasi) nomini kiriting:"
REG_ASK_PHONE = (
    "Telefon raqamingizni yuboring: pastdagi tugmani bosing yoki qo'lda kiriting "
    "(masalan, +998901234567)."
)
REG_FOREIGN_CONTACT = "Iltimos, o'zingizning telefon raqamingizni yuboring."
REG_ASK_ADDRESS = "Manzilni matn ko'rinishida kiriting (shahar, tuman, ko'cha):"
REG_ASK_LOCATION = "Lokatsiyani yuboring (ixtiyoriy) yoki «O'tkazib yuborish» tugmasini bosing."
REG_LOCATION_EXPECTED = "Lokatsiya yuboring yoki «O'tkazib yuborish» tugmasini bosing."
REG_CONFIRM = "Ma'lumotlarni tekshiring:\n\n{profile}\n\nTo'g'rimi?"
REG_DONE_NEW = "Ro'yxatdan o'tdingiz! Endi «Gul joylash» orqali e'lon joylashingiz mumkin."
REG_DONE_UPDATE = "Profil yangilandi."

# E'lon yaratish
P_ASK_CHANNEL = "E'lon qaysi kanalga chiqsin? Kanalni tanlang:"
P_NO_CHANNELS = (
    "Hozircha e'lon joylash uchun kanal ulanmagan. Administrator kanal qo'shgach, qayta urinib ko'ring."
)
P_CHANNEL_SELECTED = "Kanal: <b>{channel}</b>"
P_ASK_PHOTO = "1/4. Gul rasmini yuboring (bitta asosiy rasm)."
P_PHOTO_AS_FILE = (
    "Rasmni fayl sifatida emas, oddiy rasm (photo) ko'rinishida yuboring."
)
P_PHOTO_EXPECTED = "Iltimos, gul rasmini yuboring."
P_ASK_TITLE = "2/4. Gul nomini kiriting (masalan: Atirgul — yangi nav)."
P_ASK_DESCRIPTION = "3/4. Gul haqida qisqa tavsif yozing."
P_ASK_PRICE = "4/4. Narxni so'mda kiriting (masalan: 50000)."
P_PREVIEW = "E'lon <b>{channel}</b> kanalida yuqoridagi ko'rinishda chiqadi. Tasdiqlaysizmi?"
P_ALREADY_HANDLED = "Bu e'lon allaqachon qayta ishlangan."
P_SAVED_PUBLISHED = "E'lon saqlandi va kanalga chiqarildi."
P_SAVED_QUEUED = (
    "E'lon saqlandi. Kanalga yuborishda vaqtinchalik muammo bo'ldi — "
    "bot avtomatik qayta urinadi."
)
P_SAVED_PENDING = "E'lon saqlandi va administrator tasdig'iga yuborildi."

STATUS_LABELS = {
    "draft": "Qoralama",
    "pending": "Moderatsiyada",
    "queued": "Kanalga yuborish navbatida",
    "publishing": "Kanalga yuborilmoqda",
    "published": "Kanalga chiqarilgan",
    "rejected": "Rad etilgan",
    "archived": "Arxivlangan",
}

FIELD_LABELS = {
    "photo": "Rasm",
    "title": "Gul nomi",
    "description": "Tavsif",
    "price": "Narx",
}
FIELD_PROMPTS = {
    "photo": "Yangi rasmni yuboring.",
    "title": "Yangi gul nomini kiriting.",
    "description": "Yangi tavsifni kiriting.",
    "price": "Yangi narxni so'mda kiriting.",
}

# ---------- Bot profili (Start bosishdan oldin ko'rinadi) ----------
# «Bu bot nima qila oladi?» oynasi (512 belgigacha).
BOT_DESCRIPTION = (
    "Gul E'lonlari botiga xush kelibsiz!\n"
    "\n"
    "Gullaringizni Telegram kanalimiz orqali keng auditoriyaga taqdim eting.\n"
    "\n"
    "E'lon joylash juda oson:\n"
    "\n"
    "1. Gul rasmini yuboring.\n"
    "2. Gul nomi va tavsifini kiriting.\n"
    "3. Narxini belgilang.\n"
    "\n"
    "E'loningiz avtomatik ravishda kanalga joylanadi.\n"
    "\n"
    "Boshlash uchun «Start» tugmasini bosing."
)

# Bot profilida va ulashilganda ko'rinadi (120 belgigacha).
BOT_SHORT_DESCRIPTION = "E'lonlaringizni oson joylang va xaridorlarga taqdim eting."
