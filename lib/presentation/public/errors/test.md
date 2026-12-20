# Error state — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] Pressing “Qayta kirish” (401) sends NO request: the backend token is already dead, the session is cleared locally.

## 2. Mobile/Web Integration Test

- [ ] A 401 failure shows the “Sessiya tugadi” state and the session stays until the button is pressed.
- [ ] “Qayta kirish” (`SessionExpiredBloc`) clears the tokens, the stored account and the whole cache, then opens sign-in — the button shows only a spinner for 2 seconds first; a second tap while it runs does nothing; signing in as another user shows none of the previous user's cached data.
- [ ] Retry variants (timeout, 404, 500, unknown) call the screen's retry; 403 and 429 show no button; “no internet” draws nothing (its dialog is shown instead).

## 3. UI Test

- [ ] Round 88 px tinted tile with a soft shadow in the glyph color, 20/26 bold headline, 14/20 grey hint (max 300 px), a 48 px green button; the six variants differ only in glyph, color and wording; both themes read correctly.
