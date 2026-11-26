# Profile edit (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `PATCH auth/me/` `{full_name, phone}`; a role or verification field in the body is ignored (the answer keeps `is_verified`).
- [ ] An invalid phone is refused before any request.

## 2. Mobile/Web Integration Test

- [ ] Menu → Profil: avatar, Ism and Telefon raqam filled from the account; “Saqlash” with an empty name or an incomplete phone shows the field error and sends nothing.
- [ ] A valid save spins the button, closes the page, and the menu and header show the new name and phone.

## 3. UI Test

- [ ] Layout: a 96 px avatar with a 34 px green camera badge at its bottom right (drawn only — changing the photo is not available yet), the “Ism” and “Telefon raqam” fields 14 px apart, and the 52 px “Saqlash” button pinned at the bottom (34 px above the edge, above the keyboard when it is open).
- [ ] No overflow at 320 px with the keyboard open; both themes read correctly.
