import 'package:get/get.dart';

import 'transaction_controller.dart';

enum StatsRange { thisMonth, last3Months, allTime }

extension StatsRangeX on StatsRange {
  String get label => switch (this) {
        StatsRange.thisMonth => 'This month',
        StatsRange.last3Months => '3 months',
        StatsRange.allTime => 'All time',
      };
}

/// State for the statistics screen: the chosen period and which pie slice
/// is highlighted. The numbers come from [TransactionController].
class StatisticsController extends GetxController {
  final TransactionController _tx = Get.find();

  final range = StatsRange.thisMonth.obs;
  final touchedIndex = (-1).obs;

  DateTime? get rangeStart {
    final now = DateTime.now();
    return switch (range.value) {
      StatsRange.thisMonth => DateTime(now.year, now.month, 1),
      StatsRange.last3Months => DateTime(now.year, now.month - 2, 1),
      StatsRange.allTime => null,
    };
  }

  void setRange(StatsRange r) {
    range.value = r;
    touchedIndex.value = -1;
  }

  Map<String, double> get expenseByCategory => _tx.expenseByCategory(from: rangeStart);

  double get income {
    final from = rangeStart;
    return from == null ? _tx.totalIncome : _tx.incomeSince(from);
  }

  double get expense {
    final from = rangeStart;
    return from == null ? _tx.totalExpense : _tx.expenseSince(from);
  }

  List<MonthSummary> get monthly => _tx.monthlySummary(months: 6);

  List<double> get daily => _tx.dailyExpense(days: 30);
}
