# Profile edit (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `PATCH auth/me/` `{full_name, phone}`; a role or verification field in the body is ignored (the answer keeps `is_verified`).
- [ ] An invalid phone is refused before any request.

## 2. Mobile/Web Integration Test

- [ ] Menu → Profil: avatar, Ism and Telefon raqam filled from the account; “Saqlash” starts disabled.
- [ ] A valid save spins the button, closes the page once (the form never comes back), and the menu and header show the new name and phone.

## 3. UI Test

- [ ] Layout: a 96 px avatar with a 34 px green camera badge at its bottom right, the “Ism” and “Telefon raqam” fields 14 px apart, and the 52 px “Saqlash” button pinned at the bottom: 32 px above the screen edge on iOS, 32 px above the system navigation bar on Android, 32 px above the keyboard when it is open. The page does not scroll when dragged.
- [ ] No overflow at 320 px with the keyboard open; both themes read correctly.
- [ ] Pressing the back chevron shows a round splash and highlight, then returns to the previous screen.
- [ ] “+998” is a fixed prefix inside the phone field: it cannot be selected or deleted, only the 9 digits after it are typed (`90 123 45 67`); pasting `+998901234567` leaves one code; saving sends `+998…`.
- [ ] Phone field: bold “+998”, a thin divider, then the number (placeholder `90 123 45 67`); the name placeholder is “Masalan: Dilshod”.
- [ ] While saving, the button stays green and shows only the spinner; a second tap does nothing.
- [ ] The avatar shows the SAVED account only: typing or clearing the name field changes neither its letters nor its color until “Saqlash”; an account without a saved name shows the person glyph.
- [ ] The app bar title is “Profilni tahrirlash”.
- [ ] The camera badge and the avatar show a splash/hover highlight and open the gallery directly (no camera / gallery sheet); cancelling changes nothing.
- [ ] A chosen photo is uploaded at once (`POST files/`, then `PATCH auth/me/` with `avatar_id`; the answer’s `avatar_url` is a full public address `…/api/v1/avatars/<random>.jpg`, loaded without a token and with no `GET files/`): a spinner covers the avatar, then the photo shows here, in the home header and in the menu; the typed name and phone stay unsaved until “Saqlash”.
- [ ] A failed upload or a refused gallery permission shows an error toast and keeps the old photo.
- [ ] Avatar (shared `UserAvatar` / `EditableAvatar`): the color follows the first letter of the name (`G M S Z` green, `A H N T O‘` brown, `B I O U G‘` blue, `D J P V Sh` plum, `E K Q X Ch` olive, `F L R Y Ng` purple) and is the same on every screen; two white initials (one for a single word); a photo fills the circle with a shimmer while loading and falls back to initials if it fails; no name shows the person glyph; a group overlaps up to three and then “+N”.
- [ ] Pictures are cached on disk (`cached_network_image`): reopening a screen or the app shows a seen photo without downloading it again; after sign-out the private picture cache is empty.
- [ ] “Saqlash” is enabled only when something differs from the saved account AND the name has at least one character AND the phone has all 9 digits; otherwise it is gray with a gray label and ignores taps: nothing changed, an empty (or spaces-only) name, 8 digits or fewer. A one-letter name enables it. Changing only the photo does not enable it. Because it cannot be pressed with invalid input, the red field messages no longer appear on this form.
- [ ] The server refuses a name shorter than 3 characters (`PATCH auth/me/` → 400 `name_too_short`): the button is enabled for 1–2 letters, and pressing it shows the error toast “Ism kamida 3 ta harfdan iborat bo‘lishi kerak.” (no dialog); nothing is saved. A photo upload sends no name.
- [ ] A successful save closes the page and shows the green toast “O‘zgarishlar saqlandi” at the top; a failed save shows only the error toast and keeps the page open.
