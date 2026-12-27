import 'package:flutter/material.dart';
import 'package:manga_reader/models/manga_tag.dart';

class TagChip extends StatelessWidget {
  final MangaTag tag;
  final bool selected;
  final bool compact;
  final VoidCallback? onTap;

  const TagChip({
    super.key,
    required this.tag,
    this.selected = false,
    this.compact = false,
    this.onTap,
  });

  static const compactStyle = TextStyle(
    fontSize: 10,
    fontWeight: .w600,
    height: 1,
    leadingDistribution: .even,
  );
  static const _compactPadding = 6.0;
  static const compactInsets = (_compactPadding + 1) * 2; // Include the border.
  static const compactHeight = 16.0;
  static const defaultHeight = 22.0;

  @override
  Widget build(BuildContext context) {
    final color = Color(tag.color);
    final fg = color.computeLuminance() > 0.55
        ? const Color(0xFF1A1A1A)
        : Colors.white;
    final style = compact ? compactStyle : compactStyle.copyWith(fontSize: 11);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: compact ? compactHeight : defaultHeight,
        padding: .symmetric(horizontal: compact ? _compactPadding : 8),
        decoration: BoxDecoration(
          color: selected ? color : color.withValues(alpha: 0.18),
          borderRadius: .circular(999),
          border: Border.all(color: color.withValues(alpha: 0.55)),
        ),
        child: Center(
          widthFactor: 1,
          child: Transform.translate(
            // Latin caps sit high in the strut box.
            offset: const Offset(0, 0.5),
            child: Text(
              tag.name,
              maxLines: compact ? 1 : null,
              overflow: compact ? TextOverflow.ellipsis : null,
              style: style.copyWith(
                color: selected ? fg : color.withValues(alpha: 0.95),
              ),
              strutStyle: StrutStyle(
                fontSize: style.fontSize,
                height: 1,
                leading: 0,
                forceStrutHeight: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
