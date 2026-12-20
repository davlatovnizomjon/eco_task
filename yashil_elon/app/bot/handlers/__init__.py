from aiogram import Router

from app.bot.handlers import admin, common, my_products, products, registration, sales, start


def build_root_router() -> Router:
    root = Router(name="root")
    # Tartib muhim: bekor qilish/yordam birinchi, noma'lum xabarlar oxirida.
    root.include_routers(
        common.router,
        start.router,
        admin.router,
        sales.router,
        products.router,
        my_products.router,
        registration.router,
        common.fallback_router,
    )
    return root
