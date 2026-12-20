# Gul e'lonlari Telegram boti

Pitomniklar bot orqali gul e'lonini joylaydi; bot uni PostgreSQL'da saqlaydi va
kanalga **faqat rasm, gul nomi, tavsif va narx** ko'rinishida chiqaradi.
Pitomnikning nomi, telefoni, manzili va lokatsiyasi kanalga hech qachon chiqmaydi.

Stek: Python 3.12, Aiogram 3.34+ (Bot API 10.5), SQLAlchemy 2 (async) + asyncpg, Alembic, Redis, Docker.

## Ishga tushirish (Docker)

1. `.env` faylini to'ldiring (namuna: `.env.example`):
   - `BOT_TOKEN` — @BotFather tokeni
   - `ADMIN_IDS` — administratorlarning Telegram ID'lari (vergul bilan)
   - `POSTGRES_PASSWORD` va `DATABASE_URL` ichidagi parol bir xil bo'lsin
3. Ishga tushiring:
   ```bash
   docker compose up -d --build
   docker compose logs -f bot
   ```
   Konteyner ishga tushganda `alembic upgrade head` migratsiyalarni avtomatik bajaradi.
3. Kanallarni ulang: botda `/admin` → **Sozlamalar** → **Kanallar** → **Kanal qo'shish**.
   Telegram kanal tanlash oynasini ochadi va botni kerakli huquqlar bilan (post yuborish, tahrirlash,
   o'chirish) kanalga o'zi qo'shadi. Bir nechta kanal ulash mumkin.
   Bot administrator tomonidan kanalga admin qilib qo'shilsa ham, kanal avtomatik ro'yxatga olinadi.

## Lokal ishlab chiqish

```bash
uv venv --python 3.12 .venv
uv pip install --python .venv/bin/python -e ".[dev]"
.venv/bin/python -m pytest          # testlar (SQLite, Telegram'siz)
docker compose up -d db redis       # faqat baza va redis
# .env da DATABASE_URL host'ini localhost qiling, keyin:
.venv/bin/alembic upgrade head
.venv/bin/python -m app.main
```

## Imkoniyatlar

**Pitomnik menyusi:** Gul joylash · Mening e'lonlarim · Profilim · Yordam · Bekor qilish

- Ro'yxatdan o'tish: nom → telefon (contact tugmasi yoki qo'lda) → manzil → lokatsiya (ixtiyoriy) → tasdiqlash.
- Gul joylash: **kanal tanlash** → rasm → nom → tavsif → narx → soni → kanaldagi ko'rinishda oldindan ko'rish → tasdiqlash.
  Faqat bitta faol kanal bo'lsa, tanlash bosqichi o'tkazib yuboriladi.
  Har bosqichda xato tushuntiriladi va bosqich qayta so'raladi; «Bekor qilish» istalgan vaqtda ishlaydi.
- Mening e'lonlarim: ko'rish, tahrirlash (rasm/nom/tavsif/narx/soni), o'chirish (arxivlash).
  Kanalga chiqqan e'lon tahrirlansa yoki o'chirilsa, kanal posti ham `channel_message_id` orqali yangilanadi/o'chiriladi.

**Administrator menyusi** (`/admin`): Pitomniklar · E'lonlar · Sotuvlar · Foydalanuvchilar · Statistika · Sozlamalar

- Pitomniklarni ko'rish, bloklash / blokdan chiqarish, lokatsiyasini ko'rish, e'lonlarini ko'rish.
- E'lonlar: holat bo'yicha filtr; tasdiqlash, rad etish, qayta yuborish, arxivlash.
- Sotuvlar: administrator kanal postini botga forward qiladi, bot ko'chatni `chat_id` + `message_id` bo'yicha topadi,
  nechta sotilganini so'raydi va qoldiqdan ayiradi. Bo'limda har bir ko'chatning sotilgan va qolgan soni ko'rinadi.
  Xato yozilgan sotuvni bekor qilish mumkin; qoldiq 0 bo'lsa, postni kanaldan olib tashlash tugmasi chiqadi.
  Ko'chat soni kanal postida ko'rsatilmaydi.
- Foydalanuvchilar: administrator qo'shish/o'chirish (`.env` dagilar o'chirilmaydi).
- Statistika: pitomniklar va e'lonlar soni, holatlar bo'yicha.
- Sozlamalar → Kanallar: kanal qo'shish (Telegram'ning kanal tanlash oynasi orqali), yoqish/o'chirib qo'yish,
  botning kanaldagi huquqlarini tekshirish, har bir kanaldagi e'lonlar soni.
- Sozlamalar: chiqarish rejimini almashtirish (avtomatik ↔ moderatsiya).

**Interfeys:** Bot API 9.4+ rangli tugmalari — yashil (tasdiqlash), qizil (o'chirish, bekor qilish, bloklash),
ko'k (asosiy amallar); menyu ikonkalari; sahifalashda bosilmaydigan (disabled) tugmalar.
Eski Telegram ilovalarida tugmalar oddiy ko'rinishda chiqadi.

## Kanal posti formati

```
[ rasm ]
<b>Atirgul — yangi nav</b>

Chiroyli, sifatli va yangi navdagi atirgul.

<b>50 000 so'm</b>
```
`sendPhoto` + HTML caption. Emoji va «Tavsif:», «Narxi:» kabi yorliqlar yo'q. Foydalanuvchi matni HTML-escape qilinadi.
Nom + tavsif uzunligi Telegram caption limiti (1024) ichida bo'lishi sozlamalarda tekshiriladi.

## Ishonchlilik

- E'lon avval bazaga saqlanadi, keyin kanalga yuboriladi. Yuborish muvaffaqiyatsiz bo'lsa e'lon
  `queued` holatida qoladi, xato `last_error` ga yoziladi va **publish worker** eksponensial kutish bilan
  qayta urinadi (`PUBLISH_MAX_ATTEMPTS`). Urinishlar tugasa administrator «Qayta yuborish» qiladi.
- `429 Too Many Requests`: `retry_after` qisqa bo'lsa (`MAX_INLINE_RETRY_AFTER`) shu zahoti kutib qayta yuboriladi,
  uzun bo'lsa keyingi urinish aynan `retry_after` dan keyin rejalashtiriladi.
- Ikki marta chiqmaslik: (1) tasdiqlash `idempotency_key` (unique) bilan — takroriy bosish yangi e'lon yaratmaydi;
  (2) takroriy `update_id` Redis'da filtrlanadi; (3) yuborishdan oldin e'lon atomar `UPDATE … WHERE status='queued'`
  bilan `publishing` holatiga o'tkaziladi — faqat `queued` va `channel_message_id` bo'sh e'lon yuboriladi.
- Rasm Telegram `file_id` sifatida saqlanadi va qayta yuklanmaydi.
- Bot tokeni loglarda `<redacted>` bilan almashtiriladi; `.env` Git'ga kirmaydi.

## Ma'lumotlar bazasi

`nurseries`, `products`, `admins` (TZ 11-bo'lim) + `channels` (ulangan kanallar; `products.channel_id`)
+ `sales` (sotuvlar; qoldiq — `products.quantity`) + `bot_settings` (ish vaqtidagi sozlamalar).
Narx `NUMERIC(16,2)`. E'lon holatlari: `draft`, `pending`, `queued`, `publishing`, `published`, `rejected`, `archived`
(`queued`/`publishing` — ishonchli yuborish uchun texnik holatlar).

Backup: `scripts/backup.sh` (`pg_dump` + gzip, 14 kunlik saqlash) — cron orqali kuniga bir marta ishga tushiring.

## Buyurtmachi bilan tasdiqlanadigan masalalar (17-bo'lim) — joriy standartlar

| Savol | Hozirgi qaror | Qanday o'zgartiriladi |
|---|---|---|
| Darhol yoki admin tasdig'idan keyin? | `PUBLISH_MODE=auto` | `.env` yoki admin «Sozlamalar» |
| Tahrirda kanal posti yangilansinmi? | Ha, avtomatik | `ALLOW_EDIT=false` tahrirni o'chiradi |
| Bitta yoki bir nechta rasm? | Bitta | Keyingi versiya |
| Narx faqat so'mdami? | Ha, `UZS` | — |
| Bitta bot — bitta kanal? | Yo'q: admin bir nechta kanal ulaydi, pitomnik e'lon uchun kanal tanlaydi | Admin «Kanallar» |

## Tuzilma

```
app/
├── main.py                  # bot + publish worker
├── config/                  # settings (.env), logging (token redaction)
├── bot/
│   ├── handlers/            # start, registration, products, my_products, admin, common
│   ├── keyboards/ states/ middlewares/ filters/
│   ├── callbacks.py texts.py
├── database/                # models/, repositories/, session.py
├── services/                # registration, product, channel, admin, settings, notification
├── workers/publish_worker.py
├── utils/                   # validators, formatting
└── tests/
migrations/                  # Alembic
```
Handlerlar faqat update'larni qabul qiladi; biznes qoidalar `services`, SQL esa `repositories` qatlamida.
