import 'package:flutter/material.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/enums/sort_mode.dart';
import 'package:manga_reader/ui/pages/mangas/mangas_page_controller.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';

class SortSheet extends StatelessWidget {
  final MangasPageController controller;

  const SortSheet({super.key, required this.controller});

  static const _options = [
    (SortMode.title, AppStrings.title),
    (SortMode.lastRead, AppStrings.lastReadTime),
    (SortMode.modifiedTime, AppStrings.modifiedTime),
    (SortMode.pageCount, AppStrings.pageCount),
    (SortMode.random, AppStrings.random),
  ];

  /// Only offer the option when the list actually carries filesystem times —
  /// an older LAN server may not send the field.
  List<(SortMode, String)> get _visibleOptions =>
      controller.state.mangas.isEmpty ||
              controller.state.mangas.any((m) => m.modifiedTime != null)
      ? _options
      : _options.where((opt) => opt.$1 != SortMode.modifiedTime).toList();

  static void show(BuildContext context, MangasPageController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => SortSheet(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? UiConfig.bgDark : UiConfig.bg;
    final line = isDark ? UiConfig.lineDark : UiConfig.line;

    return StatefulBuilder(
      builder: (ctx, setState) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: .min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: .circular(16),
                    border: Border.all(color: line),
                  ),
                  child: Column(
                    mainAxisSize: .min,
                    children: [
                      _buildHeader(isDark),
                      ..._visibleOptions.map(
                        (opt) => _buildOption(context, opt, isDark, setState),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        AppStrings.sort,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white54 : Colors.black54,
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    (SortMode, String) opt,
    bool isDark,
    StateSetter setState,
  ) {
    final mode = opt.$1;
    final isCurrent = controller.state.sortMode == mode;
    final primary = Theme.of(context).colorScheme.primary;
    final textColor = isDark ? const Color(0xFFE0E0E0) : Colors.black87;

    return InkWell(
      onTap: () {
        controller.handleSort(mode);
        setState(() {});
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: isDark ? UiConfig.lineDark : UiConfig.line),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  opt.$2,
                  textAlign: .center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                    color: isCurrent ? primary : textColor,
                  ),
                ),
              ),
              if (isCurrent) AppIcon(AppIcons.check, size: 16, color: primary),
            ],
          ),
        ),
      ),
    );
  }

}
