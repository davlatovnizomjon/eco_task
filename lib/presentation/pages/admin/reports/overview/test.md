# Report numbers (admin) — boards 4.1, 4.2, 4.4, 4.5

A plan for an AI to execute against; nothing here is run unless the user asks.

## 1. API test

### `ReportsRepository.getOverview` — GET `reports/overview/?currency=&year=`

- [ ] 200 with `currency`, `income`, `expense`, `profit` (= income − expense), `tasks {total, done, active, canceled}` (total = the three together), `unfinished_value`, `year`, `first_year`, `current_year`, `monthly` (12 numbers).
- [ ] Money is summed in the asked currency only (`finish_currency` for income and expense, `currency` for the unfinished value); an unknown currency gives 400.
- [ ] A worker or a role without finance access gets 403.

## 2. Mobile/Web integration test

- [ ] The tab opens in dollars; tapping the currency chip loads so‘m and back; the year arrows reload the chart. The previous-year arrow stops at `first_year`, the next-year arrow at `current_year`.
- [ ] Cache-first: reopening shows the last answer of the same currency and year at once, then the fresh one; a failure keeps what is on screen.

## 3. UI test

- [ ] Loading shows shimmers in place of every figure and bar; the download action is dimmed. Empty data shows zeros, a gray bar and “Hali bajarilgan vazifalar yo‘q”.
- [ ] A failure with nothing to show draws the retry state.

## 4. Logical/business test

- [ ] `active` = new + waiting + in progress; `canceled` = canceled + failed. “Bajarilmagan vazifalar narxi” sums agreed prices of everything not finished and not canceled.
- [ ] A late answer for a currency or year that is no longer chosen is dropped.
