import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/category.dart';
import '../models/transaction_model.dart';
import '../utils/formatters.dart';
import '../utils/ui.dart';
import 'transaction_controller.dart';

/// State of the add / edit form. Pass an existing [TransactionModel] as
/// `Get.arguments` to edit it; pass nothing to create a new one.
class TransactionFormController extends GetxController {
  final TransactionController _tx = Get.find();

  final formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final noteCtrl = TextEditingController();

  final type = TransactionType.expense.obs;
  final category = Categories.expense.first.name.obs;
  final date = DateTime.now().obs;

  TransactionModel? editing;
  bool get isEditing => editing != null;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is TransactionModel) {
      editing = arg;
      titleCtrl.text = arg.title;
      amountCtrl.text = Fmt.plain(arg.amount);
      noteCtrl.text = arg.note ?? '';
      type.value = arg.type;
      category.value = arg.category;
      date.value = arg.date;
    }
  }

  void setType(TransactionType t) {
    if (type.value == t) return;
    type.value = t;
    final options = Categories.forType(t);
    if (!options.any((c) => c.name == category.value)) {
      category.value = options.first.name;
    }
  }

  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date.value,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      // Keep the time of day so entries on the same date stay in order.
      final old = date.value;
      date.value = DateTime(picked.year, picked.month, picked.day, old.hour, old.minute);
    }
  }

  String? validateTitle(String? v) {
    if (v == null || v.trim().isEmpty) return 'Please enter a title';
    if (v.trim().length > 40) return 'Keep the title under 40 characters';
    return null;
  }

  String? validateAmount(String? v) {
    final value = double.tryParse((v ?? '').replaceAll(',', '').trim());
    if (value == null) return 'Please enter a valid amount';
    if (value <= 0) return 'Amount must be greater than zero';
    if (value > 1000000000) return 'Amount is too large';
    return null;
  }

  void save() {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final note = noteCtrl.text.trim();
    final model = TransactionModel(
      id: editing?.id ?? TransactionModel.newId(),
      title: titleCtrl.text.trim(),
      amount: double.parse(amountCtrl.text.replaceAll(',', '').trim()),
      category: category.value,
      date: date.value,
      type: type.value,
      note: note.isEmpty ? null : note,
    );

    if (isEditing) {
      _tx.updateTransaction(model);
    } else {
      _tx.addTransaction(model);
    }
    closeTop();
    showMessage(
      isEditing ? 'Transaction updated' : 'Transaction added',
      '${model.title} · ${Fmt.money(model.amount)}',
    );
  }

  Future<void> delete() async {
    final e = editing;
    if (e == null || !await confirmDelete(e.title)) return;
    final removed = _tx.deleteTransaction(e.id);
    closeTop();
    if (removed != null) {
      showMessage('Deleted', removed.title, onUndo: () => _tx.addTransaction(removed));
    }
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    amountCtrl.dispose();
    noteCtrl.dispose();
    super.onClose();
  }
}
