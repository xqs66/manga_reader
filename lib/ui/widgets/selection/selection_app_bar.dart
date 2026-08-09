import 'package:flutter/material.dart';
import 'package:manga_reader/core/constants/app_strings.dart';

class SelectionAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int selectedCount;
  final String itemLabel;
  final VoidCallback onClear;
  final VoidCallback? onSelectAll;
  final bool isAllSelected;

  const SelectionAppBar({
    super.key,
    required this.selectedCount,
    this.itemLabel = AppStrings.item,
    required this.onClear,
    this.onSelectAll,
    this.isAllSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: IconButton(
        onPressed: onClear,
        icon: const Icon(Icons.close_rounded),
      ),
      title: Text(AppStrings.selectedCountLabel(selectedCount, itemLabel)),
      centerTitle: true,
      actions: [
        if (onSelectAll != null)
          IconButton(
            onPressed: onSelectAll,
            icon: Icon(
              isAllSelected ? Icons.deselect_rounded : Icons.select_all_rounded,
            ),
            tooltip: isAllSelected ? AppStrings.deselectAll : AppStrings.selectAll,
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
