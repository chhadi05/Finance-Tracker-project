import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Pops the top route (page, dialog or bottom sheet).
///
/// Get.back() only closes the snackbar when one is showing, so it would
/// leave the page open; popping the navigator directly avoids that.
void closeTop<T>([T? result]) => Get.key.currentState?.pop<T>(result);

void showMessage(String title, String message, {VoidCallback? onUndo}) {
  Get.closeAllSnackbars();
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(12),
    borderRadius: 14,
    duration: const Duration(seconds: 4),
    mainButton: onUndo == null
        ? null
        : TextButton(
            onPressed: () {
              Get.closeCurrentSnackbar();
              onUndo();
            },
            child: const Text('UNDO'),
          ),
  );
}

/// Asks the user to confirm a destructive action. Returns true on "Delete".
Future<bool> confirmDelete(String what) async {
  final result = await Get.dialog<bool>(
    AlertDialog(
      title: const Text('Delete transaction?'),
      content: Text('"$what" will be removed.'),
      actions: [
        TextButton(onPressed: () => closeTop(false), child: const Text('Cancel')),
        FilledButton(onPressed: () => closeTop(true), child: const Text('Delete')),
      ],
    ),
  );
  return result ?? false;
}
