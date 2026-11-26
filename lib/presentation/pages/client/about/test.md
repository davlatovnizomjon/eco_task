# About us (client) — Test Plan

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API Test

- [ ] `GET legal/about/` (title and paragraphs separated by blank lines) .
- [ ] Cached-first: a second opening shows the text at once.

## 2. Mobile/Web Integration Test

- [ ] Menu → Biz haqimizda: picture slot, the title and paragraphs.
- [ ] A failed load shows the retry state; pull-to-refresh reloads.

## 3. UI Test

- [ ] No overflow at 320 px; both themes read correctly.
