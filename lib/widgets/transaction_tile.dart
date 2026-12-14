import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/transaction_controller.dart';
import '../models/category.dart';
import '../models/transaction_model.dart';
import '../routes/app_pages.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/ui.dart';

/// Opens the add form, or the edit form when [t] is given.
void openTransactionForm([TransactionModel? t]) =>
    Get.toNamed(Routes.form, arguments: t);

void deleteWithUndo(TransactionModel t) {
  final tx = Get.find<TransactionController>();
  final removed = tx.deleteTransaction(t.id);
  if (removed != null) {
    showMessage('Deleted', removed.title, onUndo: () => tx.addTransaction(removed));
  }
}

class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar(this.category, {super.key, this.size = 44});

  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final info = Categories.find(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: info.color.withAlpha(36),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(info.icon, color: info.color, size: size * 0.5),
    );
  }
}

/// One transaction row. Tap for details, swipe left to delete.
class TransactionTile extends StatelessWidget {
  const TransactionTile(this.t, {super.key, this.showCategory = true});

  final TransactionModel t;
  final bool showCategory;

  @override
  Widget build(BuildContext context) {
    final color = t.isIncome ? AppColors.income : AppColors.expense;
    final subtitle = showCategory ? '${t.category} · ${Fmt.date(t.date)}' : Fmt.date(t.date);

    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirmDelete(t.title),
      onDismissed: (_) => deleteWithUndo(t),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.expense.withAlpha(30),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.expense),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: () => showTransactionDetails(t),
        leading: CategoryAvatar(t.category),
        title: Text(
          t.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Text(
          Fmt.signed(t.amount, income: t.isIncome),
          style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
    );
  }
}

/// Bottom sheet with every field of a transaction plus Edit / Delete.
void showTransactionDetails(TransactionModel t) {
  final context = Get.context!;
  final scheme = Theme.of(context).colorScheme;
  final color = t.isIncome ? AppColors.income : AppColors.expense;

  Widget row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 90,
              child: Text(label, style: TextStyle(color: scheme.onSurfaceVariant)),
            ),
            Expanded(
              child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

  Get.bottomSheet(
    SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                CategoryAvatar(t.category, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    t.title,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              Fmt.signed(t.amount, income: t.isIncome),
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: color),
            ),
            const SizedBox(height: 8),
            row('Type', t.type.label),
            row('Category', t.category),
            row('Date', Fmt.date(t.date)),
            if (t.note != null) row('Note', t.note!),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.expense,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      if (await confirmDelete(t.title)) {
                        closeTop();
                        deleteWithUndo(t);
                      }
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Delete'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      closeTop();
                      openTransactionForm(t);
                    },
                    icon: const Icon(Icons.edit_rounded),
                    label: const Text('Edit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
  );
}
