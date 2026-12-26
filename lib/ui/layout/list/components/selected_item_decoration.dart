import 'package:flutter/material.dart';
import 'package:manga_reader/config/ui_config.dart';

class SelectedItemDecoration extends StatelessWidget {
  final bool isSelected;
  final Widget child;

  const SelectedItemDecoration({
    super.key,
    required this.isSelected,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        borderRadius: .circular(12),
        color: isSelected
            ? (isDark ? UiConfig.primarySoftDark : UiConfig.primarySoft)
            : Colors.transparent,
        border: Border.all(
          color: isSelected ? UiConfig.primaryColor : Colors.transparent,
          width: 2,
        ),
      ),
      child: child,
    );
  }
}
