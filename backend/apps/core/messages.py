"""Text of the common API errors in the three UI languages, looked up by the error `code`.

Codes that are not listed keep the English sentence the code raised. `{minutes}` is filled from `retry_after`.
"""

Texts = dict[str, str]  # language -> message

MESSAGES: dict[str, Texts] = {
    "name_too_short": {
        "uz": "Ism kamida 3 ta harfdan iborat bo‘lishi kerak.",
        "uz-Cyrl": "Исм камида 3 та ҳарфдан иборат бўлиши керак.",
        "ru": "Имя должно состоять минимум из 3 букв.",
    },
    "invalid_credentials": {
        "uz": "Login yoki parol noto‘g‘ri.",
        "uz-Cyrl": "Логин ёки парол нотўғри.",
        "ru": "Неверный логин или пароль.",
    },
    "login_locked": {
        "uz": "Juda ko‘p noto‘g‘ri urinish bo‘ldi. {minutes} daqiqadan keyin qayta urinib ko‘ring.",
        "uz-Cyrl": "Жуда кўп нотўғри уриниш бўлди. {minutes} дақиқадан кейин қайта уриниб кўринг.",
        "ru": "Слишком много неудачных попыток. Повторите через {minutes} мин.",
    },
    "account_blocked": {
        "uz": "Hisobingiz bloklangan. Dispetcher bilan bog‘laning.",
        "uz-Cyrl": "Ҳисобингиз блокланган. Диспетчер билан боғланинг.",
        "ru": "Ваш аккаунт заблокирован. Свяжитесь с диспетчером.",
    },
    "invalid_refresh_token": {
        "uz": "Davom etish uchun qayta kiring.",
        "uz-Cyrl": "Давом этиш учун қайта киринг.",
        "ru": "Войдите снова, чтобы продолжить.",
    },
    "not_authenticated": {
        "uz": "Davom etish uchun login va parol bilan kiring.",
        "uz-Cyrl": "Давом этиш учун логин ва парол билан киринг.",
        "ru": "Чтобы продолжить, войдите по логину и паролю.",
    },
    "authentication_failed": {
        "uz": "Xavfsizlik uchun qayta kiring.",
        "uz-Cyrl": "Хавфсизлик учун қайта киринг.",
        "ru": "В целях безопасности войдите снова.",
    },
    "permission_denied": {
        "uz": "Bu amalni bajarish huquqingiz yo‘q.",
        "uz-Cyrl": "Бу амални бажариш ҳуқуқингиз йўқ.",
        "ru": "У вас нет прав для этого действия.",
    },
    "not_found": {
        "uz": "So‘ralgan ma’lumot mavjud emas yoki o‘chirilgan.",
        "uz-Cyrl": "Сўралган маълумот мавжуд эмас ёки ўчирилган.",
        "ru": "Запрошенные данные не существуют или удалены.",
    },
    "throttled": {
        "uz": "Birozdan keyin qayta urinib ko‘ring.",
        "uz-Cyrl": "Бироздан кейин қайта уриниб кўринг.",
        "ru": "Повторите попытку чуть позже.",
    },
}


def localized(code: str, language: str, retry_after: int | None = None) -> str | None:
    """The message of [code] in [language], or None when the code has no translation."""
    message = MESSAGES.get(code, {}).get(language)
    if message is None:
        return None
    return message.format(minutes=-(-(retry_after or 0) // 60))
