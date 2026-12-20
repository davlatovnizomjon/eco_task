from aiogram import F, Router
from aiogram.fsm.context import FSMContext
from aiogram.types import CallbackQuery, Message
from sqlalchemy.ext.asyncio import AsyncSession

from app.bot import texts as t
from app.bot.callbacks import RegCb
from app.bot.filters import TEXT_INPUT
from app.bot.keyboards import (
    cancel_kb,
    location_kb,
    main_menu,
    phone_kb,
    profile_kb,
    registration_confirm_kb,
)
from app.bot.states import Registration
from app.config.settings import Settings
from app.database.models import Nursery
from app.services.registration_service import NurseryProfile, RegistrationService
from app.utils.formatting import escape_html
from app.utils.validators import ValidationError

router = Router(name="registration")


def render_profile(name: str, phone: str, address: str, lat, lon, status: str | None = None) -> str:
    lines = [
        f"<b>Pitomnik nomi:</b> {escape_html(name)}",
        f"<b>Telefon:</b> {escape_html(phone)}",
        f"<b>Manzil:</b> {escape_html(address)}",
        f"<b>Lokatsiya:</b> {'yuborilgan' if lat is not None else 'kiritilmagan'}",
    ]
    if status:
        lines.append(f"<b>Holat:</b> {'bloklangan' if status == 'blocked' else 'faol'}")
    return "\n".join(lines)


async def start_registration(message: Message, state: FSMContext) -> None:
    await state.clear()
    await state.set_state(Registration.name)
    await message.answer(t.REG_ASK_NAME, reply_markup=cancel_kb())


@router.message(F.text == t.BTN_PROFILE)
async def show_profile(message: Message, nursery: Nursery | None) -> None:
    if nursery is None:
        await message.answer(t.NEED_REGISTRATION)
        return
    text = render_profile(
        nursery.name, nursery.phone, nursery.address, nursery.latitude, nursery.longitude,
        nursery.status.value,
    )
    await message.answer(text, reply_markup=profile_kb())


@router.callback_query(RegCb.filter(F.action.in_({"edit", "restart"})))
async def restart(callback: CallbackQuery, state: FSMContext) -> None:
    await callback.answer()
    if callback.message:
        await callback.message.edit_reply_markup(reply_markup=None)
        await start_registration(callback.message, state)  # type: ignore[arg-type]


@router.message(Registration.name, TEXT_INPUT)
async def got_name(message: Message, state: FSMContext, session: AsyncSession, settings: Settings) -> None:
    try:
        name = RegistrationService(session, settings).validate_name(message.text)
    except ValidationError as e:
        await message.answer(e.message)
        return
    await state.update_data(name=name)
    await state.set_state(Registration.phone)
    await message.answer(t.REG_ASK_PHONE, reply_markup=phone_kb())


@router.message(Registration.phone, F.contact)
async def got_contact(message: Message, state: FSMContext) -> None:
    contact = message.contact
    if contact.user_id is not None and contact.user_id != message.from_user.id:
        await message.answer(t.REG_FOREIGN_CONTACT)
        return
    await _save_phone(message, state, contact.phone_number)


@router.message(Registration.phone, TEXT_INPUT)
async def got_phone_text(message: Message, state: FSMContext) -> None:
    await _save_phone(message, state, message.text)


async def _save_phone(message: Message, state: FSMContext, raw: str | None) -> None:
    try:
        phone = RegistrationService.validate_phone(raw)
    except ValidationError as e:
        await message.answer(e.message)
        return
    await state.update_data(phone=phone)
    await state.set_state(Registration.address)
    await message.answer(t.REG_ASK_ADDRESS, reply_markup=cancel_kb())


@router.message(Registration.address, TEXT_INPUT)
async def got_address(message: Message, state: FSMContext, session: AsyncSession, settings: Settings) -> None:
    try:
        address = RegistrationService(session, settings).validate_address(message.text)
    except ValidationError as e:
        await message.answer(e.message)
        return
    await state.update_data(address=address)
    await state.set_state(Registration.location)
    await message.answer(t.REG_ASK_LOCATION, reply_markup=location_kb())


@router.message(Registration.location, F.location)
async def got_location(message: Message, state: FSMContext) -> None:
    try:
        lat, lon = RegistrationService.validate_location(
            message.location.latitude, message.location.longitude
        )
    except ValidationError as e:
        await message.answer(e.message)
        return
    await state.update_data(latitude=float(lat), longitude=float(lon))
    await _ask_confirm(message, state)


@router.message(Registration.location, F.text == t.BTN_SKIP)
async def skip_location(message: Message, state: FSMContext) -> None:
    await state.update_data(latitude=None, longitude=None)
    await _ask_confirm(message, state)


async def _ask_confirm(message: Message, state: FSMContext) -> None:
    data = await state.get_data()
    await state.set_state(Registration.confirm)
    await message.answer("Deyarli tayyor.", reply_markup=cancel_kb())
    profile = render_profile(
        data["name"], data["phone"], data["address"], data.get("latitude"), data.get("longitude")
    )
    await message.answer(t.REG_CONFIRM.format(profile=profile), reply_markup=registration_confirm_kb())


@router.callback_query(Registration.confirm, RegCb.filter(F.action == "confirm"))
async def confirm(
    callback: CallbackQuery, state: FSMContext, session: AsyncSession, settings: Settings,
    is_admin: bool = False,
) -> None:
    data = await state.get_data()
    profile = NurseryProfile(
        name=data["name"], phone=data["phone"], address=data["address"],
        latitude=data.get("latitude"), longitude=data.get("longitude"),
    )
    try:
        _, created = await RegistrationService(session, settings).register_or_update(
            callback.from_user.id, profile
        )
    except ValidationError as e:
        await callback.answer(e.message, show_alert=True)
        return
    await state.clear()
    await callback.answer()
    if callback.message:
        await callback.message.edit_reply_markup(reply_markup=None)
        await callback.message.answer(
            t.REG_DONE_NEW if created else t.REG_DONE_UPDATE, reply_markup=main_menu(is_admin)
        )


@router.callback_query(RegCb.filter(F.action == "confirm"))
async def confirm_stale(callback: CallbackQuery) -> None:
    await callback.answer("Ma'lumotlar allaqachon saqlangan.")


@router.message(Registration.location)
async def location_expected(message: Message) -> None:
    await message.answer(t.REG_LOCATION_EXPECTED)


@router.message(Registration.name)
@router.message(Registration.phone)
@router.message(Registration.address)
async def text_expected(message: Message) -> None:
    await message.answer(t.SEND_TEXT)
