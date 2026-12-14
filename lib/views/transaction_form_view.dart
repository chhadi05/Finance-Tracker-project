import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/transaction_form_controller.dart';
import '../models/category.dart';
import '../models/transaction_model.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/ui.dart';

/// Add or edit a transaction.
class TransactionFormView extends GetView<TransactionFormController> {
  const TransactionFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: flatAppBar(
        context,
        controller.isEditing ? 'Edit transaction' : 'New transaction',
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => closeTop()),
        actions: [
          if (controller.isEditing)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: controller.delete,
            ),
        ],
      ),
      body: Form(
        key: controller.formKey,
        // Re-check a field as soon as it changes, so old error messages clear.
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Obx(() => _TypeSwitch(value: controller.type.value, onChanged: controller.setType)),
            const SizedBox(height: 20),
            TextFormField(
              controller: controller.amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              decoration: fieldDecoration(context, 'Amount (${Fmt.currency.trim()})', Icons.payments_rounded),
              validator: controller.validateAmount,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: controller.titleCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: fieldDecoration(context, 'Title', Icons.edit_note_rounded),
              validator: controller.validateTitle,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            Obx(
              () => InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => controller.pickDate(context),
                child: InputDecorator(
                  decoration: fieldDecoration(context, 'Date', Icons.calendar_today_rounded),
                  child: Text(Fmt.date(controller.date.value)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Obx(() {
              final selected = controller.category.value;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in Categories.forType(controller.type.value))
                    ChoiceChip(
                      avatar: Icon(c.icon, size: 18, color: selected == c.name ? Colors.white : c.color),
                      label: Text(c.name),
                      selected: selected == c.name,
                      showCheckmark: false,
                      selectedColor: c.color,
                      labelStyle: TextStyle(
                        color: selected == c.name ? Colors.white : scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => controller.category.value = c.name,
                    ),
                ],
              );
            }),
            const SizedBox(height: 20),
            TextFormField(
              controller: controller.noteCtrl,
              maxLines: 3,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: fieldDecoration(context, 'Note (optional)', Icons.sticky_note_2_outlined),
            ),
            const SizedBox(height: 28),
            Obx(
              () => FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor:
                      controller.type.value.isIncome ? AppColors.income : AppColors.expense,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: controller.save,
                icon: const Icon(Icons.check_rounded),
                label: Text(
                  controller.isEditing ? 'Save changes' : 'Add ${controller.type.value.label.toLowerCase()}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Income / Expense toggle coloured green / red.
class _TypeSwitch extends StatelessWidget {
  const _TypeSwitch({required this.value, required this.onChanged});

  final TransactionType value;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget option(TransactionType type, IconData icon, Color color) {
      final selected = value == type;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(type),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: selected ? color : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: selected ? Colors.white : color),
                const SizedBox(width: 8),
                Text(
                  type.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : color,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: panelDecoration(context),
      child: Row(
        children: [
          option(TransactionType.expense, Icons.north_east_rounded, AppColors.expense),
          option(TransactionType.income, Icons.south_west_rounded, AppColors.income),
        ],
      ),
    );
  }
}
