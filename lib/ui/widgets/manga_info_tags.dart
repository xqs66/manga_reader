import 'package:flutter/material.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/ui/widgets/tag_chip.dart';

class MangaInfoTags extends StatelessWidget {
  const MangaInfoTags({
    super.key,
    required this.tags,
    this.overflowColor,
    this.onTagTap,
  });

  final List<MangaTag> tags;
  final Color? overflowColor;
  final ValueChanged<MangaTag>? onTagTap;

  static const _gap = 6.0;
  static const _height = TagChip.defaultHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width <= 0) return const SizedBox.shrink();
        if (tags.isEmpty) return const SizedBox(height: _height);

        final scaler = MediaQuery.textScalerOf(context);
        final direction = Directionality.of(context);
        final locale = Localizations.maybeLocaleOf(context);
        final chipStyle = DefaultTextStyle.of(
          context,
        ).style.merge(TagChip.compactStyle.copyWith(fontSize: 11));
        final overflowStyle = DefaultTextStyle.of(context).style.merge(
          TextStyle(fontSize: 12, fontWeight: .w600, color: overflowColor),
        );
        final chips =
            <({double left, double top, double width, MangaTag tag})>[];
        var x = 0.0;
        var y = 0.0;
        var best = (count: 0, x: 0.0, y: 0.0);

        double textWidth(String text, TextStyle style) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textScaler: scaler,
            textDirection: direction,
            locale: locale,
            maxLines: 1,
            strutStyle: StrutStyle(
              fontSize: style.fontSize,
              height: 1,
              leading: 0,
              forceStrutHeight: true,
            ),
          )..layout();
          return painter.width;
        }

        double overflowWidth(int n) =>
            textWidth(AppStrings.tagOverflowCount(n), overflowStyle) + 4;

        for (final tag in tags) {
          final w = (textWidth(tag.name, chipStyle) + 20).clamp(0.0, width);
          if (x > 0 && x + w > width) {
            x = 0;
            y += _height + _gap;
          }
          if (y > _height + _gap) break;
          chips.add((left: x, top: y, width: w, tag: tag));
          x += w + _gap;
          final remaining = tags.length - chips.length;
          if (remaining == 0 ||
              y == 0 ||
              x + overflowWidth(remaining) <= width) {
            best = (count: chips.length, x: x, y: y);
          }
        }

        Widget? overflow;
        if (best.count < tags.length) {
          chips.length = best.count;
          x = best.x;
          y = best.y;
          final n = tags.length - best.count;
          final label = AppStrings.tagOverflowCount(n);
          final w = overflowWidth(n);
          if (x > 0 && x + w > width) {
            x = 0;
            y += _height + _gap;
          }
          overflow = Positioned(
            left: direction == TextDirection.ltr ? x : null,
            right: direction == TextDirection.rtl ? x : null,
            top: y,
            height: _height,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.visible,
                style: overflowStyle,
              ),
            ),
          );
        }

        return SizedBox(
          width: width,
          height: y + _height,
          child: Stack(
            children: [
              for (final chip in chips)
                Positioned(
                  left: direction == TextDirection.ltr
                      ? chip.left
                      : width - chip.left - chip.width,
                  top: chip.top,
                  width: chip.width,
                  height: _height,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TagChip(
                      tag: chip.tag,
                      onTap: onTagTap == null
                          ? null
                          : () => onTagTap!(chip.tag),
                    ),
                  ),
                ),
              if (overflow != null) overflow,
            ],
          ),
        );
      },
    );
  }
}
