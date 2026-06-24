# 💰 Wallet Accounts App — Personal Finance Tracker for iOS

> A Swift/SwiftUI app for managing personal accounts, tracking balances, and staying on top of your finances.

Take control of your personal finances with a clean, intuitive iOS app designed for everyday money management. Create and manage multiple accounts — bank accounts, cash, savings, credit cards — and track your balances in one place. Add transactions with categories, amounts, and notes to keep a detailed record of your spending and income. The app provides a clear overview of your financial state with account summaries and transaction history, all stored locally on your device for privacy and offline access.

## 📦 What's Inside

- 💳 Create and manage multiple account types (bank, cash, savings, credit)
- 📊 Dashboard with total balance overview across all accounts
- ➕ Add income and expense transactions with amounts and descriptions
- 🏷️ Categorise transactions for organised tracking
- 📝 Add notes to individual transactions for context
- 📋 Full transaction history per account
- 💵 Running balance calculation per account
- ✏️ Edit account details and transaction records
- 🗑️ Delete accounts or individual transactions
- 🔄 Real-time balance updates when transactions are added or removed
- 💾 Local data persistence for offline access and privacy
- 🎨 Native iOS design following Apple's Human Interface Guidelines
- 📱 Optimised for iPhone with clean, readable layouts

## 🛠️ Tech Stack

![Swift](https://img.shields.io/badge/Swift-FA7343?style=flat&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0071E3?style=flat&logo=swift&logoColor=white)
![Xcode](https://img.shields.io/badge/Xcode-147EFB?style=flat&logo=xcode&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=flat&logo=apple&logoColor=white)

## 🏗️ Architecture

```
wallet_accounts_app/
├── Models/
│   ├── Account.swift                 # Account model (name, type, balance, currency)
│   ├── Transaction.swift             # Transaction model (amount, category, date, notes)
│   └── Category.swift                # Transaction category definitions
├── Views/
│   ├── DashboardView.swift           # Main screen with total balance and account list
│   ├── AccountDetailView.swift       # Single account with transaction history
│   ├── AddAccountView.swift          # Form to create a new account
│   ├── AddTransactionView.swift      # Form to add income or expense
│   ├── EditTransactionView.swift     # Modify an existing transaction
│   └── TransactionRowView.swift      # Reusable row component for transaction lists
├── Services/
│   └── DataManager.swift             # Local persistence and data operations
├── Utilities/
│   ├── CurrencyFormatter.swift       # Locale-aware currency display
│   └── DateFormatter.swift           # Consistent date formatting
└── App/
    └── WalletApp.swift               # App entry point
```

## 📱 Screens

| Screen | Description |
|--------|-------------|
| 🏠 **Dashboard** | Overview of all accounts with total balance summary |
| 💳 **Account Detail** | Single account view with balance and full transaction history |
| ➕ **Add Account** | Form to create a new account with name, type, and initial balance |
| 💵 **Add Transaction** | Record an income or expense with amount, category, and notes |
| ✏️ **Edit Transaction** | Modify the details of an existing transaction |

## 🔄 How It Works

1. **Account Creation** — User adds accounts with a name, type (bank, cash, savings, credit), and optional initial balance
2. **Transaction Recording** — For each account, the user can add income (positive) or expense (negative) transactions with a category and notes
3. **Balance Calculation** — Account balance is computed from the initial balance plus all transactions; updates instantly on any change
4. **Dashboard Summary** — The main screen aggregates all account balances into a total overview
5. **Persistence** — All accounts and transactions are stored locally via `DataManager`, ensuring data survives app restarts
6. **Editing & Deletion** — Any account or transaction can be modified or removed; balances recalculate automatically

## 🚀 How to Run

```bash
# 1. Clone the repository
git clone https://github.com/VidiPT89/wallet_accounts_app.git

# 2. Open in Xcode
open wallet_accounts_app.xcodeproj

# 3. Select an iOS simulator or connected device

# 4. Build and run (⌘R)
```

## 📝 Notes

- All data is stored **locally on the device** — no cloud sync or external servers, ensuring full privacy
- The app follows a straightforward **MVC-style architecture** suitable for a personal finance tool
- Currency formatting uses **locale-aware formatters** so amounts display correctly for different regions
- Transaction categories help organise spending but are kept simple — no complex budgeting rules
- The dashboard provides a **quick financial snapshot** without requiring navigation into individual accounts
- Designed as a personal tool — no multi-user, authentication, or bank API integration

---

Developed by **David Arsénio Martins** — *"Vidi"*
