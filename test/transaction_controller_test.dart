import 'package:finance_tracker/controllers/transaction_controller.dart';
import 'package:finance_tracker/models/transaction_model.dart';
import 'package:finance_tracker/services/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

TransactionModel tx(
  String id,
  double amount,
  TransactionType type, {
  String category = 'Food',
  String title = 'Item',
  DateTime? date,
}) =>
    TransactionModel(
      id: id,
      title: title,
      amount: amount,
      category: category,
      date: date ?? DateTime(2026, 12, 10),
      type: type,
    );

void main() {
  late InMemoryTransactionRepository repo;
  late TransactionController c;

  setUp(() {
    repo = InMemoryTransactionRepository();
    c = Get.put(TransactionController(repo));
  });

  tearDown(Get.reset);

  test('totals and balance', () {
    c.addTransaction(tx('1', 1000, TransactionType.income, category: 'Salary'));
    c.addTransaction(tx('2', 300, TransactionType.expense));
    c.addTransaction(tx('3', 200, TransactionType.expense, category: 'Bills'));

    expect(c.totalIncome, 1000);
    expect(c.totalExpense, 500);
    expect(c.balance, 500);
  });

  test('update and delete', () {
    c.addTransaction(tx('1', 100, TransactionType.expense));
    c.updateTransaction(tx('1', 250, TransactionType.expense, title: 'Edited'));
    expect(c.transactions.single.amount, 250);
    expect(c.transactions.single.title, 'Edited');

    final removed = c.deleteTransaction('1');
    expect(removed?.id, '1');
    expect(c.transactions, isEmpty);
    expect(c.deleteTransaction('missing'), isNull);
  });

  test('changes are saved to the repository', () async {
    c.addTransaction(tx('1', 100, TransactionType.expense));
    await Future<void>.delayed(Duration.zero);
    expect(repo.loadAll().map((t) => t.id), ['1']);
  });

  test('newest transactions come first', () {
    c.addTransaction(tx('old', 1, TransactionType.expense, date: DateTime(2026, 1, 1)));
    c.addTransaction(tx('new', 1, TransactionType.expense, date: DateTime(2026, 6, 1)));
    expect(c.transactions.first.id, 'new');
  });

  test('filter by type and search', () {
    c.addTransaction(tx('1', 1000, TransactionType.income, category: 'Salary', title: 'Pay'));
    c.addTransaction(tx('2', 50, TransactionType.expense, title: 'Coffee'));

    c.typeFilter.value = TypeFilter.income;
    expect(c.filteredTransactions.map((t) => t.id), ['1']);

    c.typeFilter.value = TypeFilter.all;
    c.searchQuery.value = 'coff';
    expect(c.filteredTransactions.map((t) => t.id), ['2']);
  });

  test('expenses grouped by category, largest first', () {
    c.addTransaction(tx('1', 100, TransactionType.expense, category: 'Food'));
    c.addTransaction(tx('2', 500, TransactionType.expense, category: 'Rent'));
    c.addTransaction(tx('3', 50, TransactionType.expense, category: 'Food'));
    c.addTransaction(tx('4', 999, TransactionType.income, category: 'Salary'));

    final byCat = c.expenseByCategory();
    expect(byCat.keys.toList(), ['Rent', 'Food']);
    expect(byCat['Food'], 150);
  });

  test('monthly summary covers the requested months', () {
    c.addTransaction(tx('1', 1000, TransactionType.income, date: DateTime(2026, 12, 3)));
    c.addTransaction(tx('2', 400, TransactionType.expense, date: DateTime(2026, 11, 20)));

    final months = c.monthlySummary(months: 3, now: DateTime(2026, 12, 14));
    expect(months.map((m) => m.month.month), [10, 11, 12]);
    expect(months[1].expense, 400);
    expect(months[2].income, 1000);
  });

  test('daily expense buckets', () {
    final now = DateTime(2026, 12, 14, 18);
    c.addTransaction(tx('1', 70, TransactionType.expense, date: DateTime(2026, 12, 14, 9)));
    c.addTransaction(tx('2', 30, TransactionType.expense, date: DateTime(2026, 12, 13)));

    final days = c.dailyExpense(days: 7, now: now);
    expect(days.length, 7);
    expect(days.last, 70);
    expect(days[5], 30);
  });

  test('model JSON round trip', () {
    final t = tx('9', 12.5, TransactionType.income, category: 'Gift');
    final back = TransactionModel.fromJson(t.toJson());
    expect(back.id, t.id);
    expect(back.amount, 12.5);
    expect(back.type, TransactionType.income);
    expect(back.date, t.date);
  });

  test('sample data is added only on first launch', () {
    final fresh = TransactionController(InMemoryTransactionRepository(), seedOnFirstRun: true)
      ..onInit();
    expect(fresh.transactions, isNotEmpty);
    expect(fresh.totalIncome, greaterThan(0));
    expect(fresh.totalExpense, greaterThan(0));

    final existing = TransactionController(
      InMemoryTransactionRepository([tx('1', 10, TransactionType.expense)]),
      seedOnFirstRun: true,
    )..onInit();
    expect(existing.transactions.length, 1);
  });
}
