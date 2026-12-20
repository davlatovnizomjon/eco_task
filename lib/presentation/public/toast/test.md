# Toast — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] Not applicable: the toast calls no endpoint and owns no repository or bloc.

## 2. Mobile/Web Integration Test

- [ ] `showToast(context, message, kind: ...)` from any screen shows the toast without that screen holding a `Stack` or placeholder widget; the sign-in screen's empty-field and wrong-credentials toasts go through it.
- [ ] The toast lives in the root overlay: it stays above bottom sheets and dialogs opened afterwards and survives a route change until its time runs out.
- [ ] A second toast shown while one is visible replaces the first at once (never two on screen).
- [ ] Taps on whatever is under the toast pass through it.
- [ ] The toast hides itself after 3 seconds (or the `duration` passed); it has no close button.

## 3. UI Test

- [ ] It matches the “Toast xabarlari” board: a white bordered box with 16 px corners and a soft shadow, as wide as its text (at most 340 px, at least 40 px high), 14 px medium text; success has a green check-circle, error a red cross-circle, neutral no glyph.
- [ ] It sits at the top, centred, 8 px under the status bar (the keyboard never covers it).
- [ ] It slides down while fading in (about 400 ms) and leaves more slowly, gliding up while fading out (about 700 ms), without snapping away.
- [ ] A long message wraps to two lines at most and then ends in “…”; light and dark themes both read correctly.

## 4. Logical/Business Test

- [ ] A toast whose screen was closed before its time ran out still disappears on schedule and leaves no overlay entry behind.
- [ ] Rapid repeated calls leave exactly one overlay entry at the end.
