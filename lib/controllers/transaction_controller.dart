import 'package:get/get.dart';

import '../models/transaction_model.dart';
import '../services/transaction_repository.dart';

class MonthSummary {
  final DateTime month;
  final double income;
  final double expense;
  const MonthSummary(this.month, this.income, this.expense);
}

enum TypeFilter { all, income, expense }

/// Main app state: the list of transactions plus everything derived from it
/// (totals, filters, grouping, chart data). Every change is saved automatically.
class TransactionController extends GetxController {
  TransactionController(this._repository, {this.seedOnFirstRun = false});

  final TransactionRepository _repository;

  /// Fill the app with demo transactions the very first time it is opened.
  final bool seedOnFirstRun;

  final transactions = <TransactionModel>[].obs;

  // Filters used by the transactions screen.
  final typeFilter = TypeFilter.all.obs;
  final searchQuery = ''.obs;
  final groupByCategory = true.obs;

  @override
  void onInit() {
    super.onInit();
    transactions.assignAll(_repository.loadAll());
    _sort();
    ever<List<TransactionModel>>(transactions, (items) => _repository.saveAll(items));
    if (seedOnFirstRun && !_repository.hasSavedData) loadSampleData();
  }

  // ---------------------------------------------------------------- CRUD

  void addTransaction(TransactionModel t) {
    transactions.add(t);
    _sort();
  }

  void updateTransaction(TransactionModel t) {
    final i = transactions.indexWhere((e) => e.id == t.id);
    if (i == -1) return;
    transactions[i] = t;
    _sort();
  }

  /// Removes a transaction and returns it so the caller can offer "Undo".
  TransactionModel? deleteTransaction(String id) {
    final i = transactions.indexWhere((e) => e.id == id);
    if (i == -1) return null;
    return transactions.removeAt(i);
  }

  void clearAll() => transactions.clear();

  void _sort() => transactions.sort((a, b) => b.date.compareTo(a.date));

  // -------------------------------------------------------------- Totals

  double get totalIncome => _sum(transactions, TransactionType.income);
  double get totalExpense => _sum(transactions, TransactionType.expense);
  double get balance => totalIncome - totalExpense;

  double incomeSince(DateTime from) =>
      _sum(transactions.where((t) => !t.date.isBefore(from)), TransactionType.income);
  double expenseSince(DateTime from) =>
      _sum(transactions.where((t) => !t.date.isBefore(from)), TransactionType.expense);

  static double _sum(Iterable<TransactionModel> items, TransactionType type) =>
      items.where((t) => t.type == type).fold(0.0, (s, t) => s + t.amount);

  List<TransactionModel> recent([int count = 5]) => transactions.take(count).toList();

  // ------------------------------------------------- Filtering & grouping

  List<TransactionModel> get filteredTransactions {
    final q = searchQuery.value.trim().toLowerCase();
    final filter = typeFilter.value;
    return transactions.where((t) {
      if (filter == TypeFilter.income && !t.isIncome) return false;
      if (filter == TypeFilter.expense && t.isIncome) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.category.toLowerCase().contains(q) ||
          (t.note?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  /// Filtered transactions grouped by category, biggest total first.
  Map<String, List<TransactionModel>> get groupedByCategory {
    final map = <String, List<TransactionModel>>{};
    for (final t in filteredTransactions) {
      map.putIfAbsent(t.category, () => []).add(t);
    }
    final keys = map.keys.toList()
      ..sort((a, b) => _total(map[b]!).compareTo(_total(map[a]!)));
    return {for (final k in keys) k: map[k]!};
  }

  /// Filtered transactions grouped by day, newest first.
  Map<DateTime, List<TransactionModel>> get groupedByDate {
    final map = <DateTime, List<TransactionModel>>{};
    for (final t in filteredTransactions) {
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      map.putIfAbsent(day, () => []).add(t);
    }
    return map;
  }

  static double _total(List<TransactionModel> items) =>
      items.fold(0.0, (s, t) => s + t.amount);

  // ----------------------------------------------------------- Chart data

  /// Expense total per category since [from] (all time if null), largest first.
  Map<String, double> expenseByCategory({DateTime? from}) {
    final map = <String, double>{};
    for (final t in transactions) {
      if (t.isIncome) continue;
      if (from != null && t.date.isBefore(from)) continue;
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    final entries = map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  /// Income and expense for each of the last [months] months, oldest first.
  List<MonthSummary> monthlySummary({int months = 6, DateTime? now}) {
    final ref = now ?? DateTime.now();
    return List.generate(months, (i) {
      final start = DateTime(ref.year, ref.month - (months - 1 - i), 1);
      final end = DateTime(start.year, start.month + 1, 1);
      final inMonth = transactions.where((t) => !t.date.isBefore(start) && t.date.isBefore(end));
      return MonthSummary(
        start,
        _sum(inMonth, TransactionType.income),
        _sum(inMonth, TransactionType.expense),
      );
    });
  }

  /// Expense per day for the last [days] days, oldest first.
  List<double> dailyExpense({int days = 30, DateTime? now}) {
    final ref = now ?? DateTime.now();
    // UTC dates so daylight-saving changes can't shift a day into the wrong bucket.
    final today = DateTime.utc(ref.year, ref.month, ref.day);
    final first = today.subtract(Duration(days: days - 1));
    final values = List<double>.filled(days, 0);
    for (final t in transactions) {
      if (t.isIncome) continue;
      final d = DateTime.utc(t.date.year, t.date.month, t.date.day);
      final index = d.difference(first).inDays;
      if (index >= 0 && index < days) values[index] += t.amount;
    }
    return values;
  }

  // ---------------------------------------------------------- Sample data

  void loadSampleData() {
    final now = DateTime.now();
    DateTime ago(int days) => now.subtract(Duration(days: days));
    var n = 0;
    TransactionModel tx(String title, double amount, String cat, int daysAgo, TransactionType type) =>
        TransactionModel(
          id: '${TransactionModel.newId()}_${n++}',
          title: title,
          amount: amount,
          category: cat,
          date: ago(daysAgo),
          type: type,
        );
    const inc = TransactionType.income;
    const exp = TransactionType.expense;

    transactions.addAll([
      for (var m = 0; m < 6; m++) tx('Monthly salary', 85000, 'Salary', m * 30 + 1, inc),
      tx('Website project', 25000, 'Freelance', 12, inc),
      tx('Logo design', 8000, 'Freelance', 70, inc),
      tx('Stock dividend', 4500, 'Investment', 40, inc),
      tx('Birthday gift', 5000, 'Gift', 100, inc),
      for (var m = 0; m < 6; m++) tx('House rent', 30000, 'Rent', m * 30 + 2, exp),
      for (var m = 0; m < 6; m++) tx('Electricity bill', 4200 + m * 350, 'Bills', m * 30 + 5, exp),
      tx('Groceries', 6500, 'Food', 0, exp),
      tx('Lunch with friends', 2200, 'Food', 3, exp),
      tx('Groceries', 7100, 'Food', 9, exp),
      tx('Pizza night', 1800, 'Food', 16, exp),
      tx('Groceries', 6800, 'Food', 38, exp),
      tx('Fuel', 5000, 'Transport', 4, exp),
      tx('Ride share', 900, 'Transport', 11, exp),
      tx('Fuel', 5200, 'Transport', 34, exp),
      tx('New shoes', 7500, 'Shopping', 6, exp),
      tx('Headphones', 12000, 'Shopping', 55, exp),
      tx('Pharmacy', 1500, 'Health', 8, exp),
      tx('Doctor visit', 3000, 'Health', 75, exp),
      tx('Online course', 6000, 'Education', 20, exp),
      tx('Cinema', 1600, 'Entertainment', 13, exp),
      tx('Streaming subscription', 1100, 'Entertainment', 27, exp),
      tx('Charity', 2000, 'Other', 18, exp),
    ]);
    _sort();
  }
}
