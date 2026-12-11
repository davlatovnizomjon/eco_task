# Tasks list (admin home page) — boards 1.1–1.9

A plan for an AI to execute against; nothing here is run unless the user asks.

- [ ] Board 1.1: under the header come the 44 px search field (“Qidirish” with a magnifier), the 44 px filter button and the cards (`AdminTaskCard`) 10 px apart. They scroll together; the header stays.
- [ ] Card: a 4 px left edge and a 7 px dot with the status name in the status color — “Kutilmoqda” (amber, a client order awaiting confirmation), “Ochiq” (gray), “Bajarilmoqda” (blue), “Bajarildi” (green), “Bekor qilindi” (red; both canceled and failed tasks). Then the code (`ECO-2041`), the title (one line), and four rows with a glyph: address, date and time (`24-noyabr 2026, 15:00`), who does it (`Murod Y. +2`) and the price (bold).
- [ ] A missing value reads in the gray placeholder: “Manzil ko‘rsatilmagan”, “Vaqt belgilanmagan”, “Biriktirilmagan”, “Kelishilmagan”. The price row is absent for people who may not see money.
- [ ] Board 1.2: once the list is scrolled the header casts a soft shadow, the search row scrolls away with the cards and, after about one and a half screens, a 44 px round “Tepaga qaytish” button appears above the chat button and returns to the top.
- [ ] Boards 1.3 / 1.4: the filter button opens “Holat bo‘yicha saralash”, a card floating 12 px above the bottom edge over a light scrim, with a close button and the rows Hammasi (hollow ring), Kutilmoqda, Ochiq, Bajarilmoqda, Bajarildi, Bekor qilindi (colored dots); the chosen row is bold. Picking one closes the dialog and filters the list. While a group other than Hammasi is chosen the button is green-tinted with a dot.
- [ ] Board 1.5: a focused search field has a 1.5 px green border, no magnifier, only the caret and the hint.
- [ ] Boards 1.6 / 1.7: typed text shows with a round gray clear button that empties the field and restores the list; the query goes out after a short pause; the field stays above the skeleton (1.6) and above the matching cards (1.7).
- [ ] Board 1.8: no match shows, centered 64 px under the field, “Hech narsa topilmadi” and “Boshqa so‘z bilan qidirib ko‘ring”; this empty page does not scroll, bounce or pull to refresh. An empty list with no search shows the empty text.
- [ ] Board 1.9: while the first page loads, three skeleton cards with shimmering blocks stand under the search row (a gray edge, the code and status line, the title and four glyph rows).
- [ ] A failed load keeps pull-to-refresh and shows the error with a retry; paging loads the next page near the end; a tap on a card opens its details; “+” opens the new-task form.
