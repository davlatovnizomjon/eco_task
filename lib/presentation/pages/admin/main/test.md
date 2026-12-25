# Admin UI (home page + side menu) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] No endpoints of its own: the home page reuses the repositories of its features; see their plans.
- [ ] Auth error: an expired token on any screen → 401 → the session is cleared and the router returns to sign-in.

## 2. Mobile/Web Integration Test

- [ ] Sign in as `jamshid` (admin): the home page is the task list (“Vazifalar”); there is NO bottom tab bar and NO dashboard.
- [ ] Run on a real or emulated Android/iOS device with `AppConfig.useMockData = true` and again against the live API.

## 3. UI Test

- [ ] Header (boards 1.x): burger (opens the side menu), “Vazifalar” 20 px bold, bell with a red unread badge (opens notifications) and “+” (opens the new-task form); a translucent surface with a hairline underneath.
- [ ] The bell and chat badges are loaded as soon as the home page opens, without any tap.
- [ ] Under it a 44 px search field and a 44 px filter button (see the tasks plan).
- [ ] The round chat button sits at the bottom right (58 px, green gradient, 20 px from the right edge): a white unread pill at its top right, two rings that expand and fade every 2.4 s and a short wiggle of the chat glyph; with “reduce motion” on, nothing moves. A tap opens the general chat; coming back refreshes the badges.
- [ ] No overflow or clipping at 320 px and 768 px widths; light and dark themes both read correctly; Uzbek Latin, Uzbek Cyrillic and Russian render without missing keys.

## 4. Logical/Business Test

- [ ] “Hisobot” and “Sozlamalar” are pushed screens (with a Back chevron) opened from the side menu; going back returns to the task list.
- [ ] Signing out from the menu asks for confirmation, clears the session and returns to sign-in.

## 5. Side menu (board 4.1)

- [ ] The burger opens the menu (304 px wide, 24 px radius on the right edge, dimmed scrim): the account header (64 px avatar, name 16 px bold, phone), then exactly four rows — “Hisobot”, “Sozlamalar”, “Profilni tahrirlash” and “Til” (current language on the right) — and “Chiqish” in red pinned to the bottom behind a hairline (asks to confirm). There is NO “Admin” chip, NO theme row and NO “Login va parol” row.
- [ ] “Til” (board 4.3) opens a small popover card (200 px wide, 16 px radius) right under the row, not a bottom sheet: a flag and the name — O‘zbekcha, Ўзбекча, Русский — separated by hairlines; the current one is bold with a green check. Picking one switches the whole app at once, is remembered and closes the popover; tapping outside closes it unchanged.
- [ ] A tap on a row splashes; the menu stays open behind a pushed screen.
