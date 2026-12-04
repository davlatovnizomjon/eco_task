# Admin UI (bottom tab bar) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] No endpoints of its own: the sections reuse the repositories of their features; see their plans.
- [ ] Auth error: an expired token on any section → 401 → the session is cleared and the router returns to sign-in.

## 2. Mobile/Web Integration Test

- [ ] Sign in as `jamshid` (admin): the floating bottom bar shows Asosiy, Vazifalar, Chat, Hisobot and Sozlamalar.
- [ ] Run on a real or emulated Android/iOS device with `AppConfig.useMockData = true` and again against the live API.

## 3. UI Test

- [ ] The bar is a rounded pill floating 12 px from the sides and above the system gesture area; the selected ordinary tab has a tinted pill that slides to the new tab in about 280 ms while the icon and label colours fade; it also slides when the tab is changed from elsewhere in the app.
- [ ] The Chat slot is the round primary (green) call-to-action circle with the white chat glyph and no label; nothing white or tinted shows around the circle; its red unread badge sits at the circle's top right. The other tabs show their label and no badge.
- [ ] No overflow or clipping at a small phone width (320 px) and a tablet width (768 px); the five items stay equally wide.
- [ ] Light and dark themes both read correctly; Uzbek, Russian and English render without missing keys.

## 4. Logical/Business Test

- [ ] Section state is kept when switching tabs (`IndexedStack`); every other screen opens above the shell with a Back chevron.
- [ ] Any screen can switch the selected tab through `homeTab` (0 home, 1 tasks, 2 chat, 3 reports, 4 profile).
- [ ] Signing out from the profile asks for confirmation, clears the session and resets the selected tab to home.

## 5. Side menu (boards 1.7, 1.11)

- [ ] The home avatar opens the menu: name, phone, “Admin”, “Profilni tahrirlash”, “Til” (language sheet), “Chiqish” (asks to confirm).
- [ ] Board 1.1: the tab bar reads Asosiy, Vazifalar, Chat, Hisobot, Sozlamalar; Chat is the round green slot with the unread badge, and the last tab has the gear glyph.
- [ ] The side menu looks like the client's: the header (avatar, name, phone, “Admin” chip), a 56 px “Profilni tahrirlash” row with a tinted tile and chevron, “Chiqish” in red pinned to the bottom; a “Til” row below it (globe tile, current language name) that opens the O‘zbekcha / Русский / English sheet; picking one switches the whole app at once and is remembered. A tap on a row splashes; the menu stays open behind the pushed screen.
- [ ] Board 1.1: the bottom bar is the rounded floating pill (`FloatingTabBar`); the Chat slot is the green circle with the unread badge. The home header has the avatar, the greeting, the bell and a menu button; the avatar and the menu button both open the side menu.
