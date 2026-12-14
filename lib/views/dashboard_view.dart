import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controllers.dart';
import '../controllers/transaction_controller.dart';
import '../models/category.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/ui.dart';
import '../widgets/common.dart';
import '../widgets/transaction_tile.dart';

class DashboardView extends GetView<TransactionController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    return Scaffold(
      appBar: flatAppBar(
        context,
        'Finance Tracker',
        actions: [
          Obx(
            () => IconButton(
              tooltip: 'Toggle theme',
              onPressed: theme.toggle,
              icon: Icon(theme.isDark.value ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'sample') {
                controller.loadSampleData();
              } else {
                _confirmClear();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'sample', child: Text('Load sample data')),
              PopupMenuItem(value: 'clear', child: Text('Delete all transactions')),
            ],
          ),
        ],
      ),
      body: Obx(() {
        if (controller.transactions.isEmpty) {
          return Center(
            child: SingleChildScrollView(
              child: EmptyState(
                icon: Icons.account_balance_wallet_rounded,
                title: 'No transactions yet',
                message: 'Add your first income or expense, or load sample data to explore the app.',
                action: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: openTransactionForm,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add transaction'),
                    ),
                    OutlinedButton(
                      onPressed: controller.loadSampleData,
                      child: const Text('Load sample data'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final now = DateTime.now();
        final monthStart = DateTime(now.year, now.month, 1);
        final recent = controller.recent(5);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          children: [
            BalanceCard(
              balance: controller.balance,
              income: controller.totalIncome,
              expense: controller.totalExpense,
            ),
            const SectionHeader('This month'),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Income',
                    value: Fmt.money(controller.incomeSince(monthStart)),
                    color: AppColors.income,
                    icon: Icons.south_west_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'Expenses',
                    value: Fmt.money(controller.expenseSince(monthStart)),
                    color: AppColors.expense,
                    icon: Icons.north_east_rounded,
                  ),
                ),
              ],
            ),
            const SectionHeader('Top spending this month'),
            _TopCategories(data: controller.expenseByCategory(from: monthStart)),
            SectionHeader(
              'Recent transactions',
              action: 'See all',
              onAction: () => Get.find<NavController>().goTo(1),
            ),
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Column(children: [for (final t in recent) TransactionTile(t)]),
            ),
          ],
        );
      }),
    );
  }

  void _confirmClear() {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete all transactions?'),
        content: const Text('This removes every transaction and cannot be undone.'),
        actions: [
          TextButton(onPressed: () => closeTop(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              controller.clearAll();
              closeTop();
            },
            child: const Text('Delete all'),
          ),
        ],
      ),
    );
  }
}

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  final double balance;
  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.gradientStart, AppColors.gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.gradientStart.withAlpha(90),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Available balance', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              Fmt.money(balance),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(child: _total('Total income', income, Icons.arrow_downward_rounded)),
              Container(width: 1, height: 40, color: Colors.white24),
              const SizedBox(width: 16),
              Expanded(child: _total('Total expenses', expense, Icons.arrow_upward_rounded)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _total(String label, double value, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  Fmt.money(value),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Up to four categories with a bar showing their share of this month's spending.
class _TopCategories extends StatelessWidget {
  const _TopCategories({required this.data});

  final Map<String, double> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Panel(child: Text('No expenses recorded this month.'));
    }
    final total = data.values.fold(0.0, (a, b) => a + b);
    final top = data.entries.take(4);
    return Panel(
      child: Column(
        children: [
          for (final e in top)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  CategoryAvatar(e.key, size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                            ),
                            Text(Fmt.money(e.value), style: const TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: e.value / total,
                            minHeight: 7,
                            color: Categories.find(e.key).color,
                            backgroundColor: Categories.find(e.key).color.withAlpha(30),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
