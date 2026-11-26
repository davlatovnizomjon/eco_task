# Client home (menu, header, dispatcher) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] The home page loads THREE things when it opens: the order list (`GET tasks?...`), the profile (`GET account`, backend `auth/me/`) and the unread counter (`GET notifications/unread-count/`, only the number; no inbox rows) that fills the red badge of the menu's “Bildirishnomalar” row; a failure of the last two is silent (a dialog only for “no internet”).
- [ ] Dispatcher contacts: `GET support/` (shared `public/dialogs/dispatcher_sheet`, own bloc) is sent ONLY when the headset button is tapped (never when the home page opens) and ONLY while the contacts are not known yet: the first opening shows the shimmer skeleton (at least 0.6 s) then the contacts, later openings show them at once with NO request; a 404 means “nothing published” and shows the empty text, not an error.
- [ ] Sign-out: `POST auth/logout/` revokes the token; the local session is cleared even when the request fails.

## 2. Mobile/Web Integration Test

- [ ] The home page opens a dialog ONLY for “no internet” (the non-dismissible “Internet yo‘q” dialog); a 401, 403, 404, 429, 500, a timeout or any other failure of the unread counter or the order list opens no dialog (the list shows its error state).
- [ ] Sign in as `client` / `client`: the header shows the avatar, “Xayrli kun,” and the name; the active orders list and the “Buyurtma berish” button are visible.
- [ ] With no active order the empty state “Hozircha faol buyurtma yo‘q” shows; while loading, five skeleton cards.
- [ ] Headset opens the dispatcher sheet (error state: a red tile, “Ma’lumot yuklanmadi” and a “Qayta urinish” button for ANY failure — no internet, server, timeout; the title shows no hours line): working hours, a call row (`tel:`) and a Telegram row (`t.me`); while contacts load two skeleton rows show.
- [ ] Avatar and burger open the left menu: Profil, Arxiv, Bildirishnomalar (red badge with the unread count), Maxfiylik siyosati (opens the web page in the browser), Biz haqimizda, and Chiqish at the bottom.
- [ ] The menu rows (Profil, Arxiv, Bildirishnomalar, Biz haqimizda) push their screen WITHOUT closing the menu: the menu stays open behind the pushed screen and is still open after Back; Maxfiylik siyosati opens the web page the same way; the sign-out question opens over the open menu.
- [ ] Menu look: a rounded (24 px) right edge with a soft shadow; the header has a 64 px avatar, the name (18 px bold) and the phone; rows are 56 px tall with a 36 px tinted tile, the title, optional gray value / red badge and a chevron; “Chiqish” (red, bold, no chevron) sits at the bottom under a hairline.
- [ ] “Til” row shows “O‘zbekcha”; tapping it opens the “Ilova tili” popup (200 px card) below the row with O‘zbekcha (flag, tinted, check mark), Ўзбекча and Русский; a tap outside or on any language closes it — the app is Uzbek only, so nothing changes.
- [ ] Chiqish asks “Hisobdan chiqasizmi?”; confirming returns to the sign-in screen; “Bekor qilish” keeps the session.

## 3. UI Test

- [ ] No overflow at 320 px; a long name truncates in the header and in the menu.
- [ ] Light and dark themes both read correctly; the menu rows keep a 56 px touch height.
- [ ] The header, the menu, and the sheet buttons have screen-reader labels (`Dispetcher bilan bog‘lanish`, `Menyuni ochish`).
