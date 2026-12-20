# Client home (menu, header) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] The home page loads THREE things when it opens: the order list (`GET tasks?...`), the profile (`GET account`, backend `auth/me/`) and the unread counter (`GET notifications/unread-count/`, only the number; no inbox rows) that fills the red badge of the menu's “Bildirishnomalar” row; a failure of the last two is silent (a dialog only for “no internet”).
- [ ] Sign-out: `POST auth/logout/` revokes the token; the local session is cleared even when the request fails.

## 2. Mobile/Web Integration Test

- [ ] The home page opens a dialog ONLY for “no internet” (the non-dismissible “Internet yo‘q” dialog); a 401, 403, 404, 429, 500, a timeout or any other failure of the unread counter or the order list opens no dialog (the list shows its error state).
- [ ] Sign in as `client` / `client`: the header shows the avatar, “Xayrli kun,”, the name, “+” and the menu button; the active orders list is visible, with no button under it.
- [ ] With no active order the empty state “Hozircha faol buyurtma yo‘q” shows; while loading, three skeleton cards.
- [ ] The header “+” opens the one-page order form; it works both with and without active orders. The home header has no dispatcher button; the dispatcher is a menu row.
- [ ] The burger opens the left menu (tapping the header avatar does nothing): Profilni tahrirlash, Buyurtmalar tarixi, Bildirishnomalar (red badge with the unread count), Dispetcher, Maxfiylik siyosati (opens the web page in the browser), Biz haqimizda, and Chiqish at the bottom.
- [ ] The menu rows (Profilni tahrirlash, Buyurtmalar tarixi, Bildirishnomalar, Biz haqimizda) push their screen WITHOUT closing the menu: the menu stays open behind the pushed screen and is still open after Back; Maxfiylik siyosati opens the web page the same way; the sign-out question opens over the open menu.
- [ ] Menu look: a rounded (24 px) right edge with a soft shadow; the header has a 64 px avatar, the name (18 px bold) and the phone; rows are 56 px tall with a 36 px tinted tile, the title, optional gray value / red badge and a chevron; “Chiqish” (red, bold, no chevron) sits at the bottom under a hairline.
- [ ] The menu has a “Til” row (globe tile, current language name, chevron) between “Dispetcher” and “Maxfiylik siyosati”; it opens the language sheet (O‘zbekcha / Русский / English, radio marks). Choosing a language repaints the whole app at once with no missing keys, closes the sheet and is remembered after a restart.
- [ ] Chiqish asks “Hisobdan chiqasizmi?”; confirming returns to the sign-in screen; “Bekor qilish” keeps the session.

## 3. UI Test

- [ ] No overflow at 320 px; a long name truncates in the header and in the menu.
- [ ] Light and dark themes both read correctly; the menu rows keep a 56 px touch height.
- [ ] The header and menu buttons have screen-reader labels (`Buyurtma berish`, `Menyuni ochish`).
- [ ] The header “+” and menu buttons show a round splash when pressed and a highlight under a hovering pointer.
- [ ] A client without a full name (empty or full order list alike) is shown as “Mijoz” with the person-glyph avatar in the header and the menu, never as the login; the profile form’s name field is empty, and uploading a photo does not save a name.
- [ ] Coming back from the order form (header “+” or the empty state’s button) reloads the order list, so a first order appears although the empty list has no pull-to-refresh.
- [ ] Pressing “Chiqish” in the dialog: the red button shows only a spinner, “Bekor qilish” keeps its white surface and dark label (never gray), both ignore taps and the dialog cannot be dismissed.
- [ ] Menu → Dispetcher (headset, blue tile) opens the dispatcher sheet over the open menu: `GET support/` is sent only then (a skeleton on the first opening, cached afterwards); the sheet offers a call (`tel:`) and Telegram (`t.me`); a failure shows the retry state inside the sheet.
