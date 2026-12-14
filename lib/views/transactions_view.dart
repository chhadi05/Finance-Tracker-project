import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/transaction_controller.dart';
import '../models/category.dart';
import '../models/transaction_model.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/transaction_tile.dart';

/// All transactions, searchable, filterable by type and grouped by
/// category (default) or by date.
class TransactionsView extends GetView<TransactionController> {
  const TransactionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: flatAppBar(
        context,
        'Transactions',
        actions: [
          Obx(
            () => IconButton(
              tooltip: controller.groupByCategory.value ? 'Group by date' : 'Group by category',
              onPressed: controller.groupByCategory.toggle,
              icon: Icon(
                controller.groupByCategory.value
                    ? Icons.calendar_month_rounded
                    : Icons.category_rounded,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) => controller.searchQuery.value = v,
              decoration: fieldDecoration(context, 'Search title, category or note', Icons.search_rounded),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Obx(
              () => SizedBox(
                width: double.infinity,
                child: SegmentedButton<TypeFilter>(
                  segments: const [
                    ButtonSegment(value: TypeFilter.all, label: Text('All')),
                    ButtonSegment(value: TypeFilter.income, label: Text('Income')),
                    ButtonSegment(value: TypeFilter.expense, label: Text('Expense')),
                  ],
                  selected: {controller.typeFilter.value},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => controller.typeFilter.value = s.first,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() {
              final items = controller.filteredTransactions;
              if (items.isEmpty) {
                return Center(
                  child: SingleChildScrollView(
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      title: controller.transactions.isEmpty ? 'Nothing here yet' : 'No matches',
                      message: controller.transactions.isEmpty
                          ? 'Tap "Add" to record your first transaction.'
                          : 'Try a different search or filter.',
                    ),
                  ),
                );
              }
              return controller.groupByCategory.value
                  ? _CategoryGroups(groups: controller.groupedByCategory)
                  : _DateGroups(groups: controller.groupedByDate);
            }),
          ),
        ],
      ),
    );
  }
}

class _CategoryGroups extends StatelessWidget {
  const _CategoryGroups({required this.groups});

  final Map<String, List<TransactionModel>> groups;

  @override
  Widget build(BuildContext context) {
    final entries = groups.entries.toList();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final e = entries[i];
        final info = Categories.find(e.key);
        final isIncome = info.type == TransactionType.income;
        final total = e.value.fold(0.0, (s, t) => s + t.amount);
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            decoration: panelDecoration(context),
            clipBehavior: Clip.antiAlias,
            child: Theme(
              // Hide the divider lines ExpansionTile draws when open.
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                key: PageStorageKey('cat_${e.key}'),
                initiallyExpanded: true,
                leading: CategoryAvatar(e.key, size: 40),
                title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${e.value.length} transaction${e.value.length == 1 ? '' : 's'}'),
                trailing: Text(
                  Fmt.signed(total, income: isIncome),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isIncome ? AppColors.income : AppColors.expense,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                children: [for (final t in e.value) TransactionTile(t, showCategory: false)],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DateGroups extends StatelessWidget {
  const _DateGroups({required this.groups});

  final Map<DateTime, List<TransactionModel>> groups;

  @override
  Widget build(BuildContext context) {
    final entries = groups.entries.toList();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final e = entries[i];
        final net = e.value.fold(0.0, (s, t) => s + t.signedAmount);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      Fmt.dayHeader(e.key),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    Fmt.signed(net, income: net >= 0),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: net >= 0 ? AppColors.income : AppColors.expense,
                    ),
                  ),
                ],
              ),
            ),
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Column(children: [for (final t in e.value) TransactionTile(t)]),
            ),
          ],
        );
      },
    );
  }
}
