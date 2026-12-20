class ServiceError(Exception):
    """Foydalanuvchiga ko'rsatiladigan biznes-qoida xatosi."""

    def __init__(self, message: str) -> None:
        super().__init__(message)
        self.message = message


class NotFoundError(ServiceError):
    def __init__(self, message: str = "E'lon topilmadi.") -> None:
        super().__init__(message)


class NurseryBlockedError(ServiceError):
    def __init__(self) -> None:
        super().__init__(
            "Hisobingiz administrator tomonidan bloklangan. Yangi e'lon joylay olmaysiz."
        )


class InvalidStateError(ServiceError):
    pass
