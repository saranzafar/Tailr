# Tailr V1 — Design Spec

**Date:** 2026-07-05
**Status:** Approved by user
**Scope:** Version 1 — fully offline tailoring management app. Supabase cloud backup is Phase 2 (schema is sync-ready from day one, but no network code ships in V1).

## Vision

An offline-first digital notebook for tailors (Pakistan / South Asia focus). Faster than paper: register a customer in under 30 seconds, create an order in under a minute, enter measurements in under 2 minutes. No login, no account, no internet required.

## Decisions (settled with user)

| Decision | Choice |
|---|---|
| V1 scope | Offline only; Supabase backup in Phase 2 |
| Database | Drift (SQLite) |
| State management | Riverpod |
| Navigation | go_router |
| Localization | English + Urdu (full RTL) in V1, ARB/intl |
| Notifications | flutter_local_notifications, local only |
| Currency | Displayed as "Rs.", plain numbers, no conversion |
| Units | Inches by default, unit label per field |
| Templates | Pre-seeded, editable: Shalwar Kameez, Pant, Kameez Shalwar (Ladies), Coat, Waistcoat, Sherwani, School Uniform, Abaya |

## Tech stack

- Flutter (Android-first), Material 3
- Drift for SQLite with reactive queries
- Riverpod for state; go_router for navigation
- flutter_local_notifications for delivery reminders
- Fonts: warm display face (e.g. Fraunces) + Inter/Noto Sans body + Noto Nastaliq Urdu for Urdu — all bundled as assets (no runtime font fetching; offline-first)
- Icons: Lucide (`lucide_icons_flutter`, actively maintained as of 2026) — always paired with text labels

Researched versions (July 2026): drift 2.34, flutter_riverpod 3.3.x, go_router 17.3, flutter_local_notifications 22.x (requires core library desugaring + Android 14 exact-alarm permission handling), lucide_icons_flutter 3.1.x.

## Visual design

- Calm, warm palette anchored on chocolate brown (#5D4037 family), cream/off-white surfaces, black text
- Status colors fixed app-wide: green = success/ready, orange = warning/due, red = error/overdue
- No gradients, no clutter; big touch targets (min 56dp), large type, one primary action per screen, one-thumb reachable
- Each order status has one fixed color + icon chip everywhere

## Project structure (feature-first)

```
lib/
  app/            # app widget, router, theme, localization setup
  core/           # constants, extensions, shared widgets (buttons, chips, inputs)
  data/
    db/           # Drift database, tables, DAOs, seed data
    repositories/ # plain-Dart repositories over DAOs
  features/
    onboarding/   # welcome + language picker
    dashboard/
    customers/
    measurements/ # templates, template editor, measurement entry
    orders/       # list, create, detail, status timeline
    search/
    settings/     # language, backup placeholder, about
  l10n/           # en + ur ARB files
```

Each feature folder holds its own screens, widgets, and Riverpod providers.

## Data model (Drift tables)

All tables carry `createdAt`, `updatedAt`, `deletedAt` (soft delete), and `syncStatus` (`local`/`synced`) so Phase 2 backup is purely additive.

- **customers** — id (uuid), name, phone, whatsapp?, email?, address?, notes?
- **measurement_templates** — id, name, icon, sortOrder, isArchived
- **template_fields** — id, templateId, label, type (number|text|dropdown|checkbox|date), options (JSON, for dropdowns), unit?, sortOrder
- **measurements** — id, customerId, templateId, label (e.g. "Eid suit 2026"), takenAt, notes
- **measurement_values** — measurementId, fieldId, value (stored as text)
- **orders** — id, orderNumber (auto `TLR-0001`), customerId, garmentType, quantity, measurementId?, deliveryDate, isUrgent, advanceAmount, totalAmount, specialInstructions, status
- **order_events** — id, orderId, event/status, note?, occurredAt — written automatically on every status change; powers the timeline
- **customer_preferences** — id, customerId, text (free-form, e.g. "prefers loose fitting")

Order statuses: Received → Cutting → Stitching → Trial → Ironing → Ready → Delivered, plus Cancelled.

## Key screens & flows

- **First launch:** welcome slides → language choice (English / اردو) → dashboard. No account.
- **Dashboard:** stat cards (customers, active, ready, due today, overdue) → quick actions (Add Customer, New Order, Search, Measurements) → "Due soon" list.
- **Customer profile:** header with call/WhatsApp shortcuts; sections for Measurements, Orders, Preferences.
- **Measurement entry:** template picker → large single form, numeric keypad for numbers, auto-advance on done, auto-save draft, pinned Save button.
- **Order creation:** single fast flow — customer → garment/template → dates & payment → save. Under a minute.
- **Order detail:** status stepper (tap advances with confirmation), timeline, payment summary (advance / remaining).
- **Search:** global — matches name, phone, order number, garment; reachable from dashboard and app bars.
- **Notifications:** scheduled when delivery date set — "delivery tomorrow", "delivery today", overdue nudge; cancelled/rescheduled on change.

## Error handling & data safety

- All writes via repositories in transactions
- Drafts auto-saved during measurement/order entry; crash loses nothing
- Soft deletes only; destructive actions require confirmation
- No permissions beyond notifications

## Testing

- Unit tests for repositories/DAOs against in-memory Drift
- Widget tests for critical flows: add customer, create order, enter measurement
- App startup smoke test

## Performance targets

Startup < 2s on low-end Android; open customer < 1s; save instant; search instant (SQL LIKE with indexes on name/phone/orderNumber).

## Out of scope for V1

Supabase backup/sync, photos, PDF export, WhatsApp sharing, invoices, inventory, reports, multi-shop, voice input.
