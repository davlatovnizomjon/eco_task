# Task details (admin) — boards 2.1–2.6, 2.8–2.11

A plan for an AI to execute against; nothing here is run unless the user asks.

- [ ] Header: back arrow, the code (`ECO-2041`) and, only while the task is open, the three-dot button. The page is a column of cards 10 px apart that scrolls under the pinned bottom buttons; it loads with a spinner and has no pull-to-refresh.
- [ ] Head card: the status-colored left edge, the dot with the status name, the title, the description and a row of up to four square photos; with more, the fourth is veiled with “+N” (N = photos not shown). A photo opens the viewer at that photo.
- [ ] Facts card: “Manzil” (one line, chevron, opens the address sheet), “Belgilangan vaqt”, “Yaratilgan” (local time of the device) and “Narxi”. Missing values are gray (“Kelishilmagan”, “Vaqt belgilanmagan”, “Manzil ko‘rsatilmagan”); a canceled or failed task has its price crossed out. The price row is absent for people who may not see money.
- [ ] Client card with a round call button when the phone is known (`client_phone`, staff only); not shown on a done task.
- [ ] Board 2.1, open with nobody assigned: the dashed card “Xodim biriktirilmagan” and the button “Xodim biriktirish” both open the form with the staff sheet.
- [ ] Board 2.2, open with a team: “Jamoa / N ta xodim” with up to three avatars and “+N”; “Bajarishga yo‘naltirish” starts the work (`to_status: IN_PROGRESS`) and the page turns into board 2.3.
- [ ] Board 2.3, in progress: “Bajarildi” completes the task (`COMPLETED`); “Bajarilmadi” opens the reason sheet titled “Bajarilmadi” and closes the task as `FAILED` with the typed reason. While a request is in flight the buttons ignore taps; a failure shows a toast and leaves the task as it was.
- [ ] Board 2.4, done: no menu and no buttons; with figures there is “Hisob-kitob” (agreed price, paid, expense, profit = paid − expense, red when negative).
- [ ] Board 2.5, canceled or failed: no menu and no buttons; the reason card shows the reason and the day it happened.
- [ ] Board 2.6: the three dots open a 236 px menu under the header — Tahrirlash, Ulashish, Vazifani bekor qilish (red); a tap outside closes it.
- [ ] Board 2.8: the cancel sheet has the code under its title, a close X and the hint “Sabab mijoz va jamoaga yuboriladi.”; the red button is gray until a reason is typed; the sheet rises with the keyboard.
- [ ] Board 2.9: the address sheet shows the full address and “Xaritada ochish” (without a pin it searches the address).
- [ ] Board 2.10: the “Jamoa” sheet has a fixed height, scrolls inside, and every row has a tappable phone and a call button (copies the number when the device cannot call).
- [ ] The floating sheets stand 24 px above the bottom edge on iOS (twice the boards' 12, by the owner's decision).
- [ ] Board 2.11: the shared `PhotoViewer` — round X, swipeable photo, centered thumbnails with the shown one ringed in white and the others dimmed.
- [ ] A client order in review (“Kutilmoqda”) has only the “Tasdiqlash” button (`to_status: OPEN`) and the menu.
- [ ] All glyphs are SVG files from `assets/icons/`.
