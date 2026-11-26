# Claude Design prompt — simplify Eco Tasks

Paste everything below the line into Claude Design (attach the current design canvas / HTML boards if you have them).

---

## Role

You are a senior product designer. Redesign **Eco Tasks** into a much simpler product. Keep the brand and visual language, but
cut the number of screens and the amount of UI on each screen.

## Product (what it really is)

A simple task-coordination app for a plant-nursery company. Four roles:

| Role | Who | Core job |
|---|---|---|
| Admin | owner | sees everything, creates people and tasks, reads reports |
| Manager | assistant | creates and assigns tasks, reviews finished work, talks to clients and workers |
| Worker | field staff | sees today's tasks, updates progress, chats |
| Client | customer | places an order (a task), follows its status, chats with the dispatcher |

Core objects: **task** (open → in progress → review → completed / failed / canceled), **person** (staff or client),
**chat** (one-to-one or group, with voice/video calls), **notification**, **report**.

## The problem

The app has grown to about **80 screens** (admin 26, manager 26, worker 17, client 11, auth 1) plus about 40 dialogs and
sheets. The product itself is simple, so this is too much. Users get lost, and the admin and manager screens are near
copies of each other.

Current screens per role (admin/manager): dashboard, today, tasks, task detail, my-task, task notes, task form, team,
employee, employee tasks, member form, clients, rating, reports, stats, chats, conversation, chat info, new chat,
new group, group edit, call, notifications, profile, profile edit, login change.

## Goal

**Roughly halve the screen count or better**, with each role seeing only what it needs. Every screen must answer "what do I
do here?" in one glance. Prefer one strong screen with sections, tabs or bottom sheets over several thin screens.

### Target structure (adjust if you find something better, and explain why)

- **Navigation:** keep the floating bottom tab bar. At most **4 tabs** per role (5 only with a very good reason).
- **Admin / Manager (about 8–10 screens, same layout; the admin only adds owner-only parts):**
  1. **Home** — merge dashboard + today: a few key numbers and today's tasks.
  2. **Tasks** — list with status filter chips; tapping opens one **Task detail** (merge task detail + my-task + notes + progress into one screen with sections).
  3. **Task form** — one screen (or one full-height sheet) for create and edit.
  4. **Chat** — list; **Conversation** (info and edit move into a sheet); "new chat" and "new group" become one sheet; **Call** stays its own full-screen.
  5. **People** — one list with tabs (Staff / Clients); one **Person detail** that includes that person's tasks; add/edit person in a sheet.
  6. **Reports** — one screen with a period switcher and 3–4 tabs (tasks, people, clients); merge reports + stats + rating.
  7. **Profile** — one screen with inline editing of name, phone, login and password, plus theme and logout. No separate edit screens.
  8. **Notifications** — a simple list (can open from a bell icon instead of a tab).
- **Worker (about 5–6 screens):** Home (today's tasks) · Task detail (with progress and notes) · Chat + Conversation + Call · Statistics · Profile.
- **Client (about 4–5 screens):** Orders list · Order detail · New order (reduce the 3-step wizard to a single short form or 2 steps) · Chat · Profile (notifications can sit in a bell icon).
- **Auth:** one sign-in screen.

### Rules for simplifying

1. **Do not duplicate by role.** Design one layout for admin and manager and mark the owner-only elements. Worker and client reuse the same task and chat patterns.
2. **Sheets over screens** for short actions: filters, pickers, add/edit person, new chat, assign workers, due date, reject / fail reason, theme.
3. **Progressive disclosure:** show the 3–4 most important fields first; put the rest under "More" or in a sheet.
4. **One primary action per screen**, clearly visible (for example the "New task" button).
5. **Fewer numbers, fewer cards.** Dashboards show 3–4 numbers at most. No decorative widgets.
6. **Consistency:** the same list row, card, chip, empty state, loading state and confirmation pattern everywhere.
7. **Mobile first, thumb-friendly:** minimum 44 px touch targets, content comfortably above the bottom bar, safe areas respected.
8. Every list needs: loading skeleton, empty state, error state with retry, and pull-to-refresh.
9. Destructive actions (delete, fail, cancel) always ask for confirmation.

## Visual constraints (keep)

- Brand: green. Light and dark themes, both must be designed.
  - Light: primary `#15803D`, primary tint `#E3F3E8`, background `#F2F5F3`, card `#FFFFFF`, line `#DCE2DA`, text `#15201A`.
  - Dark: primary `#3BC189`, primary tint `#163527`, background `#0F1411`, card `#171E1A`, line `#2B362F`, text `#E6ECE7`.
  - Wordmark forest green `#0B3D2A`.
- Fonts: **Onest** (body and UI) and **Unbounded** (headings, wordmark, big numbers).
- All UI text is **Uzbek (Latin)**. Use real Uzbek labels, for example: Asosiy, Vazifa, Hisobot, Profil, Buyurtmalar,
  Xabarlar, Jamoa, Mijozlar, Yangi vazifa, Saqlash, Bekor qilish.
- Everything must be buildable in Flutter with standard widgets (no exotic effects). Use tokens only, no one-off colors.

## Deliverables

1. **Screen inventory table:** old screen → new screen or sheet (or "removed"), with a one-line reason. Show old vs new screen counts per role.
2. **Navigation map** per role (tabs, pushed screens, sheets).
3. **Designs** for every remaining screen and sheet, in **light and dark**, at phone size (390 × 844), with the loading,
   empty and error states of the main lists.
4. **Core user flows** (3–5 steps each): admin creates and assigns a task · worker completes a task · manager reviews it ·
   client places an order and follows it.
5. A short **design-system sheet**: tokens, list row, card, chip, button, sheet, empty state, tab bar.
6. A **list of open questions**, if something in the product is unclear. Do not invent business features that are not in
   the description above.

Start with the inventory and navigation map, wait for my approval, then produce the visual screens.
