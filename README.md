# 💳 carteira2026

> *Two people. One shared wallet. Finally, a way to stop arguing about who paid for dinner.*

A native iOS expense tracker built in SwiftUI — designed specifically for two users who share costs, split bills, and need to know, at any moment, exactly who owes what.

---

## What this is

This started as a private app. Connected to a real database, with real names, real profile photos, and real transaction history. It worked. We used it daily.

Then I decided to share the code — so I stripped everything: no backend, no credentials, no faces. What's left is the architecture, the logic, and the UI. Clean, open, honest.

---

## What's inside

- **Dashboard** — spending overview for the current period, with budget progress and category breakdown
- **Expense list** — filterable by period (day / week / month / year) and category, with full edit and delete support
- **Stats view** — totals, daily average, category distribution, and personal vs. shared breakdown
- **Shared view** — tracks expenses since the last settlement, shows who owes whom and how much
- **Account settlement** — closes the shared balance with a single tap, logging each settlement historically
- **Budget management** — set monthly limits per user, with automatic alerts at 80% and 100%
- **PIN protection** — each profile can be locked with a 4-digit PIN (SHA-256 hashed, stored in UserDefaults)
- **Period navigator** — move freely through days, weeks, months, and years without losing your filters
- **Two-user system** — each user has their own name, colour, and data; names are editable at any time

---

## Tech stack

![Swift](https://img.shields.io/badge/Swift-5.0-orange?style=flat&logo=swift)
![SwiftUI](https://img.shields.io/badge/SwiftUI-%40Observable-blue?style=flat&logo=swift)
![iOS](https://img.shields.io/badge/iOS-18%2B-black?style=flat&logo=apple)
![Storage](https://img.shields.io/badge/Storage-JSON%20local-green?style=flat)
![CryptoKit](https://img.shields.io/badge/CryptoKit-SHA--256-purple?style=flat)

---

## Architecture

```
carteira/
├── Models/          — Expense, Budget, Settlement (Codable)
├── ViewModels/      — ExpenseViewModel (@Observable, all business logic)
├── Views/           — Dashboard, List, Stats, Shared, Settings, Password, Splash
├── Components/      — Reusable UI: ExpenseRowView, PeriodNavigatorView, ButtonStyles
└── Services/        — LocalStorageManager (JSON persistence in Documents directory)
```

All state lives in a single `@Observable` `ExpenseViewModel`. Views read from it. No singletons, no environment objects scattered around.

---

## Data persistence

Everything is stored locally as JSON files in the app's Documents directory — one file per data type (`expenses.json`, `budgets.json`, `settlements.json`). No account needed. No internet required. No third party involved.

This version was adapted from the original which used a Supabase backend. The interface, the logic, and the models are identical — only the storage layer changed.

---

## Honest notes

- The original app had real user photos and real names. They're gone. Replaced with SF Symbols and "Utilizador 1 / Utilizador 2". The bones are all still there.
- The two-user model is hardcoded by design — this was built for exactly two people, not for teams or groups.
- There is no iCloud sync in this version. If you delete the app, the data goes with it.
- The settlement system assumes both users are honest. No blockchain required.
- Dark mode only. Light mode was never considered.

---

## Context

Part of my iOS development journey at **CESAE Digital** — where I went from *"what is a view"* to building full SwiftUI apps with observable state, local persistence, and two-factor wallet arguments.

Previous project: a Premier League stats viewer. This one has higher stakes — real money, real people, real consequences.

---

## What's next

The local version works perfectly for a single device. The interesting version — the one that actually synchronises between two iPhones in real time — exists. It just isn't public.

---

*Built with SwiftUI. Tested with real grocery bills. Argued over zero times, because the app settles it.*
