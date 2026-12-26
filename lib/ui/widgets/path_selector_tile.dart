import 'package:flutter/material.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/extensions/string_ext.dart';

class PathSelectorTile extends StatelessWidget {
  final IconData icon;
  final String? label;
  final String? path;
  final String hint;
  final bool isSelected;
  final VoidCallback onTap;

  const PathSelectorTile({
    super.key,
    required this.icon,
    this.label,
    this.path,
    required this.hint,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mute = isDark ? UiConfig.muteDark : UiConfig.mute;
    final ink = Theme.of(context).colorScheme.onSurface;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: .circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: .circular(12),
            border: .all(
              color: isSelected
                  ? const Color(0xFFB9DDF7)
                  : Theme.of(context).dividerColor,
            ),
            color: isSelected
                ? (isDark ? UiConfig.primarySoftDark : const Color(0xFFF3FAFF))
                : Theme.of(context).scaffoldBackgroundColor,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    if (label != null)
                      Text(
                        label!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: mute,
                        ),
                      ),
                    if (label != null) const SizedBox(height: 3),
                    Text(
                      isSelected ? path!.displayPath() : hint,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? ink : mute,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.add_circle_outline_rounded,
                size: 20,
                color: isSelected ? UiConfig.primaryColor : mute,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
