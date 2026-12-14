import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controllers.dart';
import '../widgets/transaction_tile.dart';
import 'dashboard_view.dart';
import 'statistics_view.dart';
import 'transactions_view.dart';

/// Shell with bottom navigation: Dashboard, Transactions, Statistics.
class HomeView extends GetView<NavController> {
  const HomeView({super.key});

  static const _pages = [DashboardView(), TransactionsView(), StatisticsView()];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: IndexedStack(index: controller.index.value, children: _pages),
        floatingActionButton: const FloatingActionButton.extended(
          onPressed: openTransactionForm,
          icon: Icon(Icons.add_rounded),
          label: Text('Add'),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.index.value,
          onDestinationSelected: controller.goTo,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Transactions',
            ),
            NavigationDestination(
              icon: Icon(Icons.pie_chart_outline_rounded),
              selectedIcon: Icon(Icons.pie_chart_rounded),
              label: 'Statistics',
            ),
          ],
        ),
      ),
    );
  }
}
