# Account form (admin) — boards 5.4–5.7, 5.14, 5.16, 5.5, 5.15

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API test

- [ ] Open: `POST users/` with `username` (the phone's digits), a generated `password`, `role` (WORKER or ASSISTANT; CLIENT for clients), `full_name` (first + last), `phone`, `specialty` (staff, one of Bog‘bon, Haydovchi, Ishchi, Elektrik, Santexnik, Payvandchi; another value is 400) or `address` (clients).
- [ ] Edit: `GET users/{id}/`, then `PATCH users/{id}/` with the changed fields (staff may switch between worker and manager). Delete: `DELETE users/{id}/` answers `deleted` or `deactivated`.

## 2. Mobile/Web integration test

- [ ] A new account shows its login (the phone's digits) and temporary password in a dialog, then the form closes and the list refreshes. “Saqlash” closes and refreshes. “O‘chirish” asks first (“Xodimni o‘chirasizmi?” / “Mijozni o‘chirasizmi?”), then deletes and closes.

## 3. UI test

- [ ] Staff form: avatar, Ism, Familiya, Telefon raqam (+998 prefix, the hint “Shu raqam orqali ilovaga kiradi.” when opening), the “Lavozim” segment (Xodim / Menejer) and “Mutaxassislik” opening a sheet with six radio rows and a close X. Client form: the same name and phone fields and “Manzil”. Buttons are pinned 34 px above the bottom: “Qo‘shish”, or “Saqlash” with a red “O‘chirish” under it when editing.
- [ ] Nothing is red before the first submit; then the first invalid field's message shows in the error toast and the field turns red.

## 4. Logical/Business test

- [ ] The photo of an account cannot be changed from here yet (the backend only lets people change their own photo).
