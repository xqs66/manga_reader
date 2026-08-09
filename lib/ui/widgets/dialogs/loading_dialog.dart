import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/ui/widgets/loading_widget.dart';

/// Blocking dialog shown while an async operation (delete, etc.) runs.
class LoadingDialog extends StatelessWidget {
  final String message;

  const LoadingDialog({super.key, this.message = AppStrings.loading});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: .circular(16)),
        content: Row(
          children: [
            const LoadingWidget(height: 24, width: 24, size: 24),
            const SizedBox(width: 16),
            Text(message),
          ],
        ),
      ),
    );
  }
}

/// Runs [action] while showing a non-dismissible [LoadingDialog], closing it
/// when the future completes (successfully or not).
Future<T?> runWithLoading<T>(
  Future<T> Function() action, {
  String message = AppStrings.loading,
}) async {
  Get.dialog(LoadingDialog(message: message), barrierDismissible: false);
  try {
    return await action();
  } finally {
    if (Get.isDialogOpen ?? false) Get.back();
  }
}
