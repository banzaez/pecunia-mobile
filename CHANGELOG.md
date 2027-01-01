# Changelog

## 3.3.1

- Simplify the home screen, transaction form, shopping lists, loans, analytics and settings. Improve layouts for larger text.
- Preview missed recurring transactions and preserve the selected day across short months with database schema 14.
- Account for partial loan payments in the monthly plan and check exchange rates before recording payments.
- Prevent duplicate expenses at shopping list checkout and protect wallet currency when linked records exist.
- Compare matching periods in analytics and respect custom navigation order.

## 3.3.0

- Open the monthly estimate below the wallet balance to review scheduled expenses, same-currency loan payments and savings goals. Setting money aside does not create an expense.
- Manage category limits in monthly analytics and check the remaining budget before saving a new expense. Compare changes by category with the previous period.
- Pin recent transaction templates per wallet. Use the Android home screen widget to open a new expense or income form.
- Edit goals, customize their colors and icons, and review completed goals in the archive. Use quick contributions and check the amount available before reserving more.
- Search categories, recover a draft in the current session, swipe to repeat, and save several transactions in succession.
- Switch between charts, review the largest expense and open the transactions behind a category change.
- Configure two shortcuts in More, search settings and see the last backup date. New installations can set an opening balance without recording income.
- Database schemas 12 and 13 add goals, contributions, pinned presets, goal styles and opening balances.
- Hide redundant daily totals on the home screen when a day has only one transaction, and streamline internal state/navigation architecture (single source of truth in Riverpod, event-driven provider updates, `StatefulShellRoute`).

## 3.2.0

- Enter amounts with a built-in calculator, pick frequent categories and repeat a transaction by holding it on the home screen.
- Hide transaction amounts and daily totals alongside the wallet balance.
- Recognize categories by color across transaction entry, history and analytics. Small percentages now display more accurately.
- Open shopping mode from a list, check off products by tapping their names and distinguish projected spending from actual overspending.
- Find upcoming loan payments sooner and expand a payment to see principal, interest and remaining debt.

## 3.1.0

- **Loans & Credits**:
  - Added full payment schedule view for loans
- **Analytics**:
  - Added analytics summary sharing and refined category breakdown layout
- **Shopping Lists**:
  - Optimized receipt OCR scanner with localized Tesseract and parser caching
  - Added multiline shopping item input and refined quick-add bar
- **UX & Polish**:
  - Visual and layout improvements across home, transaction form, and navigation

## 3.0.1

- **Profile & Settings**:
  - Split Currency & Rates and Security into dedicated settings sections
- **Shopping Lists**:
  - Refined shopping list card layout, checkout option tiles, and bulk import UI

## 3.0.0

- **Shopping Lists**:
  - Dedicated Lists screen with templates (4 built-in + custom saved templates), favorites, and local price history
  - Smart quick-input parsing (quantity, units, price) and multi-line bulk import
  - Department grouping, manual sorting, planned vs actual prices, and live total forecast
  - Checkout flow to create or update a linked expense transaction and move remaining items to a new list
  - On-device Android receipt OCR (English, Russian, Ukrainian) and barcode scanning (EAN-8, EAN-13, UPC-A, UPC-E, Code 128)
- **Loans & Credits**:
  - Track annuity and differentiated loans, credit cards (credit limit and grace period), and personal debts (owed by you or to you)
  - Payment schedule calculator, early repayment strategies (reduce term or reduce payment), payment history, and search
- **Navigation & UI**:
  - Swipeable main navigation shell with custom vector icons and standardized bottom sheets
  - Added "Last year" preset in date pickers

## 2.7.0

- Analytics is now a full tab in the bottom navigation bar
- Quick access to transfers directly from the new transaction form
- Redesigned date and period pickers with quick presets (Today, Yesterday, Last 7/30 days, This/Last month, This year)
- Wallets screen now displays total balance across all accounts, individual balances, and lets you switch the active wallet with a tap
- Configurable auto-lock delay (immediately, 3s, 15s, 1m, 5m) and tactile/visual feedback on wrong PIN
- Interactive quick-start checklist for new users and one-tap filter reset in empty search results

## 2.6.0

- Automatic currency rates synchronization and currency rates management screen
- Wallet-to-wallet transfers with exchange rate support
- Recurring transactions management screen and form
- CSV transaction import support
- New "Auto registration" finance category and updated localizations
- Security hardening: screenshot protection and OS backup exclusions

## 2.5.0

- Complete visual redesign with warm light and dark themes
- New app icon, splash screen, and custom typography (`Onest`, `Inter`, `IBMPlexMono`)
- Redesigned floating bottom navigation bar, home cards, analytics charts, and category grids
- Updated Google Play store screenshots and feature graphic

## 2.4.0

- Monthly category budgets with alert notifications and analytics progress
- Recurring transactions support
- Custom date range filtering in analytics
- Balance sparklines, transaction undo, amount expression calculator, and haptic feedback
- Added 8 new languages: Arabic, German, Italian, Japanese, Korean, Portuguese, Turkish, and Chinese
- Backup password validation, SQL initialization, and UI/UX improvements

## 2.3.1

- Improved analytics scrolling: the chart now scrolls smoothly with the category list while keeping the period selector pinned
- Stability and usability improvements

## 2.2.0

- SQLCipher at-rest encryption with automatic migration from plaintext DB
- Encrypted `.pecunia` backups (legacy plaintext `.db` restore still supported)
- Confirm dialog before backup restore
- Optional app lock (PIN / biometrics)
- Android R8 minify/shrink for release
- CI on pull requests; Android Play release only via manual workflow
- Dependabot for pub / Actions / Gradle
- Bump app to 2.2.0; AGP 9.5.3, Kotlin 2.5.0, Gradle 9.9.4
- Remove bulky `mockups/` from the repository
- Docs: README, LICENSE, release notes update

## 2.1.1

- Prior stable release before security hardening
