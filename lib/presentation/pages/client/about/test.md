# About us (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `GET legal/about/` → `{title, message, updated_at, image_url, instagram, instagram_url}`; paragraphs are separated by blank lines; picture and Instagram fields are empty when not set in the admin.
- [ ] Cached-first: a second opening shows the text at once.

## 2. Mobile/Web Integration Test

- [ ] Menu → Biz haqimizda: the picture runs up to the top edge of the screen (220 px under the status bar; without one, a green-tinted area with the leaf tile) with only a round back button over it, then the title and paragraphs on a white sheet; loading shows only a plain platform spinner (no shimmer).
- [ ] With an Instagram account set, the card “Instagramda kuzating / @name / O‘tish” is pinned to the bottom of the screen (it never scrolls; the picture and the text scroll behind it) and opens the page outside the app; a failed launch shows an error toast. Without an account there is no card.
- [ ] A failed load shows the retry state. There is NO pull-to-refresh on this page: reopening it loads again.

## 3. UI Test

- [ ] No overflow at 320 px; both themes read correctly.
- [ ] Nothing published (404 `legal_document_not_found`, or an empty title and text): the leaf tile, “Ma’lumot hali qo‘shilmagan” and “Kompaniya haqidagi ma’lumotlar tez orada shu yerda paydo bo‘ladi”, no picture area, no error toast; dragging it does nothing (no scroll, no bounce).
- [ ] Animation: scrolling up folds the picture with a parallax, the bar turns solid and “Biz haqimizda” fades in (and back); on opening, the title, the paragraphs and the Instagram card fade in while rising, one after another. Loading, empty and error keep the usual solid bar.
- [ ] Status bar: over the open picture the clock and battery are white; once the bar turns solid (and with no picture) they are dark in the light theme. After leaving the page, other screens show dark icons again.
