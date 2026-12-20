from dataclasses import dataclass
from decimal import Decimal

from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.config.settings import Settings
from app.database.models import Nursery, NurseryStatus
from app.database.repositories import NurseryRepository
from app.utils.validators import ValidationError, clean_text, normalize_phone


@dataclass(slots=True)
class NurseryProfile:
    name: str
    phone: str
    address: str
    latitude: float | None = None
    longitude: float | None = None


class RegistrationService:
    def __init__(self, session: AsyncSession, settings: Settings) -> None:
        self.session = session
        self.settings = settings
        self.repo = NurseryRepository(session)

    def validate_name(self, value: str | None) -> str:
        return clean_text(value, "Pitomnik nomi", self.settings.nursery_name_max_length)

    def validate_address(self, value: str | None) -> str:
        return clean_text(value, "Manzil", self.settings.address_max_length)

    @staticmethod
    def validate_phone(value: str | None) -> str:
        return normalize_phone(value)

    @staticmethod
    def validate_location(latitude: float, longitude: float) -> tuple[Decimal, Decimal]:
        if not (-90 <= latitude <= 90 and -180 <= longitude <= 180):
            raise ValidationError("Lokatsiya noto'g'ri.")
        return Decimal(str(round(latitude, 6))), Decimal(str(round(longitude, 6)))

    async def register_or_update(self, telegram_user_id: int, profile: NurseryProfile) -> tuple[Nursery, bool]:
        """Yangi pitomnikni ro'yxatdan o'tkazadi yoki mavjud profilni yangilaydi.

        Qaytaradi: (pitomnik, yangi_yaratildimi).
        """
        name = self.validate_name(profile.name)
        phone = self.validate_phone(profile.phone)
        address = self.validate_address(profile.address)
        lat = lon = None
        if profile.latitude is not None and profile.longitude is not None:
            lat, lon = self.validate_location(profile.latitude, profile.longitude)

        nursery = await self.repo.get_by_telegram_id(telegram_user_id)
        created = nursery is None
        if nursery is None:
            nursery = Nursery(telegram_user_id=telegram_user_id, status=NurseryStatus.ACTIVE)
            self.repo.add(nursery)
        nursery.name = name
        nursery.phone = phone
        nursery.address = address
        nursery.latitude = lat
        nursery.longitude = lon
        try:
            await self.session.commit()
        except IntegrityError:
            # Parallel takroriy update: boshqa so'rov allaqachon yaratgan.
            await self.session.rollback()
            nursery = await self.repo.get_by_telegram_id(telegram_user_id)
            if nursery is None:
                raise
            return await self.register_or_update(telegram_user_id, profile)
        return nursery, created
