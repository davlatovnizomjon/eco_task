from aiogram.fsm.state import State, StatesGroup


class Registration(StatesGroup):
    name = State()
    phone = State()
    address = State()
    location = State()
    confirm = State()


class ProductCreate(StatesGroup):
    channel = State()
    photo = State()
    title = State()
    description = State()
    price = State()
    quantity = State()
    confirm = State()


class ProductEdit(StatesGroup):
    value = State()


class AdminInput(StatesGroup):
    new_admin_id = State()
    channel_pick = State()
    sale_quantity = State()
