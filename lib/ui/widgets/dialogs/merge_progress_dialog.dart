import 'package:flutter/material.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/ui/widgets/progress_view.dart';

/// Non-dismissible progress dialog used by both merge entry points.
///
/// Wrapped in [PopScope] so the system back button cannot remove it: callers
/// close it explicitly once the merge finishes, and popping it early would make
/// their later `Get.back()` close the page underneath.
class MergeProgressDialog extends StatelessWidget {
  final int current;
  final int total;

  const MergeProgressDialog({
    super.key,
    required this.current,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: .circular(16)),
        title: const Text(AppStrings.merging),
        content: ProgressView(
          current: current,
          total: total,
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
        ),
      ),
    );
  }
}
