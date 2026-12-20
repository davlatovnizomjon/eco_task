"""Bot avatarini o'rnatadi: .venv/bin/python scripts/set_avatar.py [rasm.jpg]

Standart rasm: assets/bot_avatar.jpg (kvadrat JPEG, Telegram uni doira qilib ko'rsatadi).
"""
import asyncio
import sys
from pathlib import Path

from aiogram import Bot
from aiogram.types import FSInputFile, InputProfilePhotoStatic

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from app.config.settings import get_settings  # noqa: E402


async def main() -> None:
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "assets" / "bot_avatar.jpg"
    bot = Bot(get_settings().bot_token.get_secret_value())
    try:
        await bot.set_my_profile_photo(photo=InputProfilePhotoStatic(photo=FSInputFile(path)))
        print(f"Avatar o'rnatildi: {path.name}")
    finally:
        await bot.session.close()


if __name__ == "__main__":
    asyncio.run(main())
