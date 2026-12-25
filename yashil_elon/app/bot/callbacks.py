from aiogram.filters.callback_data import CallbackData


class RegCb(CallbackData, prefix="reg"):
    action: str  # confirm | restart | edit


class DraftCb(CallbackData, prefix="draft"):
    action: str  # confirm | cancel


class MyProductCb(CallbackData, prefix="my"):
    action: str  # list | view | edit | delete | delete_yes
    product_id: int = 0
    page: int = 0


class EditCb(CallbackData, prefix="edit"):
    product_id: int
    field: str


class AdminProductCb(CallbackData, prefix="ap"):
    action: str  # filters | list | view | approve | reject | retry | archive
    product_id: int = 0
    page: int = 0
    flt: str = "all"


class AdminNurseryCb(CallbackData, prefix="an"):
    action: str  # list | view | block | unblock | location
    nursery_id: int = 0
    page: int = 0


class AdminSaleCb(CallbackData, prefix="sl"):
    action: str  # list | undo
    sale_id: int = 0
    page: int = 0


class AdminUserCb(CallbackData, prefix="au"):
    action: str  # add | remove | list
    user_id: int = 0


class AdminSettingsCb(CallbackData, prefix="as"):
    action: str  # toggle_mode | check_channel


class ChannelPickCb(CallbackData, prefix="ch"):
    channel_id: int


class AdminChannelCb(CallbackData, prefix="ac"):
    action: str  # list | view | toggle | check | add
    channel_id: int = 0
