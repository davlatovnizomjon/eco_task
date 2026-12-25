from app.bot import texts as t
from app.bot.commands import ADMIN_COMMANDS, USER_COMMANDS
from app.bot.keyboards import main_menu


def _texts(markup) -> list[str]:
    return [b.text for row in markup.keyboard for b in row]


def test_admin_panel_button_only_for_admin():
    assert t.BTN_ADMIN_PANEL not in _texts(main_menu())
    assert t.BTN_ADMIN_PANEL not in _texts(main_menu(is_admin=False))
    assert t.BTN_ADMIN_PANEL in _texts(main_menu(is_admin=True))


def test_main_menu_has_no_cancel_button():
    assert t.BTN_CANCEL not in _texts(main_menu(is_admin=True))


def test_admin_command_only_in_admin_menu():
    assert "admin" not in [c.command for c in USER_COMMANDS]
    assert "admin" in [c.command for c in ADMIN_COMMANDS]


def test_report_commands_only_for_admin():
    user = {c.command for c in USER_COMMANDS}
    admin = {c.command for c in ADMIN_COMMANDS}
    assert {"excel", "royxat"} <= admin
    assert not ({"excel", "royxat", "admin"} & user)
