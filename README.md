# Finance Tracker (Flutter + GetX)

A Finance Tracker app for recording daily income and expenses, organised by category, with a dashboard and charts.

## Features

- **Add, edit and delete transactions**: title, amount, category, date, type (Income/Expense) and an optional note.
  - Tap a transaction to see its details, then choose Edit or Delete.
  - Swipe a transaction left to delete it. Every delete can be undone from the snackbar.
- **Dashboard**: available balance, total income and total expenses, this month's totals, top spending categories and recent transactions.
- **Transactions screen**: grouped by category (with a total per category) or by date, with a search box and an All / Income / Expense filter.
- **Statistics screen** (built with `fl_chart`):
  - Donut chart of expenses by category; tap a slice or a legend row to highlight it.
  - Bar chart of income vs expenses for the last 6 months.
  - Line chart of daily spending for the last 30 days.
  - Period filter: this month, 3 months, or all time.
- Data is saved on the device with `get_storage`.
- Light and dark mode, remembered between launches.
- On first launch the app is filled with sample transactions, so every screen and chart has data to show. Use **Delete all transactions** in the dashboard menu to start empty, and **Load sample data** to bring the demo data back.

## State management (GetX)

| Piece | Role |
| --- | --- |
| `TransactionController` | Holds the reactive list of transactions (`RxList`), handles add, update and delete, computes totals, filters, grouping and chart data. Saves every change automatically with `ever()`. |
| `TransactionFormController` | Form state for the add/edit screen (type, category, date and text fields) plus validation. Created by a route binding and removed when the page closes. |
| `StatisticsController` | The selected period and the highlighted pie slice. |
| `NavController`, `ThemeController` | Bottom-navigation tab and light/dark mode. |

The UI uses `Obx` widgets and `GetView<T>`, navigation uses `GetMaterialApp` named routes (`Get.toNamed`) with bindings, and dialogs, bottom sheets and snackbars use GetX helpers.

## Project structure

```
lib/
  main.dart                     App entry, GetMaterialApp
  bindings/initial_binding.dart Global controllers
  routes/app_pages.dart         Named routes + form binding
  models/                       TransactionModel, categories
  services/                     Storage repository (GetStorage / in-memory)
  controllers/                  GetX controllers
  views/                        Dashboard, Transactions, Form, Statistics, Home shell
  widgets/                      Reusable tiles, cards, empty states
  utils/                        Theme, formatters, dialog/snackbar helpers
test/
  transaction_controller_test.dart
```

## Running

You need the Flutter SDK (3.22 or newer).

```bash
git clone https://github.com/chhadi05/Finance-Tracker-project.git
cd Finance-Tracker-project
flutter pub get
flutter test
flutter run            # Android, iOS, Windows or Chrome
```

To run it in a browser: `flutter run -d chrome`.

To change the currency symbol, edit `Fmt.currency` in `lib/utils/formatters.dart`.
