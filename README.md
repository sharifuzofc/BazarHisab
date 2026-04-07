# Bazar Hisab – Smart Offline Expense Manager

A professional, fully offline Flutter mobile application for managing daily market and grocery expenses. Built for university project demonstration with clean architecture, multiple modules, statistics, and productivity tools. **No backend, no cloud, no API** – all data stored locally with Hive.

## Tech Stack

- **Flutter** (latest stable) + **Dart**
- **Hive** – local NoSQL database
- **Provider** – state management
- **fl_chart** – pie, bar, and weekly charts
- **flutter_slidable** – swipe to delete
- **intl** – date & currency formatting
- **Material 3** UI

## Features

### 1. Splash Screen
- App logo and name: **Bazar Hisab**
- Loading animation (CircularProgressIndicator)
- Auto-navigate to Home after 2 seconds

### 2. Home Dashboard
- **Today’s total**, **This week’s**, **This month’s** expense cards
- **Quick actions**: Add Expense, History, Statistics, Budget, Categories
- **Recent expenses** list
- FAB: Add Expense

### 3. Add Expense
- **Item name**, **Amount**, **Category**, **Date**, **Notes** (optional)
- Category from managed list (with icons)
- Currency from settings
- Validation (amount, required fields)
- Edit/Delete when opened from history

### 4. Expense History
- Full scrollable list with **date grouping** (Today, Yesterday, or date)
- **Swipe to delete** (Slidable)
- Tap to **edit** or view details
- Each card: item name, amount, category, date

### 5. Search & Filter
- Search by **item name** or **category**
- Filters: **Today**, **This week**, **This month**, **Custom date range**

### 6. Category Management
- **Default categories**: Grocery, Food, Transport, Medicine, Bills, Other
- **Add**, **Edit**, **Delete** categories
- **Assign icons** (Material Icons) per category
- Categories screen from Home → Categories

### 7. Budget Manager
- **Set monthly budget**
- **Set per-category budget** (this month)
- **Budget used** and **Remaining**
- **Warning** when budget exceeded (red card + message)

### 8. Statistics & Charts (fl_chart)
- **Total expenses**
- **Category pie chart** (spending by category %)
- **Weekly spending bar chart** (last 7 days)
- **Category bar chart**
- **Category breakdown** list with %

### 9. Daily / Weekly / Monthly Summary
- Shown on **Home** (Today, Week, Month cards)
- Shown in **Statistics** (total + charts)

### 10. Dark Mode
- **Light** and **Dark** theme
- Toggle in **Settings**
- Preference stored in Hive

### 11. Settings
- **Dark mode** toggle
- **Currency** selection (BDT, USD, EUR, INR, GBP)
- **Reset all data** (expenses, categories, budgets; restores default categories)
- **About** (app name, version, short description)
- **App version** (1.0.0)

### 12. Local Data (Hive)
- **Expense** model – id, itemName, amount, category, date, note
- **CategoryModel** – id, name, iconCodePoint, sortOrder
- **BudgetModel** – id, monthKey, categoryName, amount
- Settings (currency, dark mode) in Hive boxes
- Data persists after app restart

### 13. UI
- Material 3, card-based layout, consistent spacing
- **Bottom navigation**: Home, History, Statistics, Budget, Settings
- Smooth transitions, empty states, input validation

### 14. Navigation
- **Bottom Navigation Bar**: Home | History | Statistics | Budget | Settings
- FAB on Home for Add Expense
- Categories screen opened from Home (Quick action)

### 15. Folder Structure

```
lib/
├── main.dart
├── database/
│   └── hive_init.dart          # Hive init & adapter registration
├── models/
│   ├── expense.dart
│   ├── expense.g.dart
│   ├── category_model.dart
│   ├── category_model.g.dart
│   ├── budget_model.dart
│   └── budget_model.g.dart
├── services/
│   ├── expense_service.dart
│   ├── category_service.dart
│   ├── budget_service.dart
│   └── settings_service.dart
├── providers/
│   ├── expense_provider.dart
│   ├── theme_provider.dart
│   ├── category_provider.dart
│   ├── budget_provider.dart
│   └── settings_provider.dart
├── screens/
│   ├── splash_screen.dart
│   ├── main_screen.dart        # Bottom nav container
│   ├── home_screen.dart
│   ├── add_expense_screen.dart
│   ├── expense_history_screen.dart
│   ├── statistics_screen.dart
│   ├── budget_screen.dart
│   ├── categories_screen.dart
│   └── settings_screen.dart
├── utils/
│   ├── app_theme.dart
│   └── constants.dart
└── widgets/                    # (shared widgets as needed)
```

## Run the App

```bash
flutter pub get
flutter run
# Or: flutter run -d chrome
# Build APK: flutter build apk
```

Open the project in **Android Studio** and run on a device or emulator. No internet required.

## Demo Flow (for presentation)

1. **Splash** – Logo, name, loading → Home
2. **Home** – Show Today/Week/Month totals, Quick actions, Recent list
3. **Add Expense** – Add item (e.g. Rice, ৳150, Grocery)
4. **History** – Date groups, search, filter, swipe to delete, tap to edit
5. **Statistics** – Total, pie chart, weekly bar, category bar, breakdown
6. **Budget** – Set monthly budget, set category budgets, see used/remaining
7. **Categories** – Add/Edit/Delete, assign icons
8. **Settings** – Dark mode, Currency, Reset data, About

This project meets the requirements for a **professional offline expense manager** suitable for a university project demo.
