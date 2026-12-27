import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/ui/widgets/tag_chip.dart';

/// Paint both lines together so a fast scroll doesn't mount a separate
/// gesture recognizer, decoration and paragraph widget for every small tag.
class MangaListTags extends StatelessWidget {
  const MangaListTags({super.key, required this.tags, this.onTap});

  final List<MangaTag> tags;
  final ValueChanged<MangaTag>? onTap;

  static const _height = TagChip.compactHeight;
  static const _gap = 4.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (tags.isEmpty || width <= 0) return const SizedBox.shrink();
        final direction = Directionality.of(context);
        final scaler = MediaQuery.textScalerOf(context);
        final locale = Localizations.maybeLocaleOf(context);
        final base = DefaultTextStyle.of(context).style;
        final style = base.merge(TagChip.compactStyle);
        final counter = base.merge(UiConfig.listTileSubtitleStyle);
        final cells = <_Cell>[];
        var x = 0.0;
        var y = 0.0;
        var best = (count: 0, x: 0.0, y: 0.0);

        Rect place(double w) {
          if (x > 0 && x + w > width) {
            x = 0;
            y += _height + _gap;
          }
          final left = direction == TextDirection.ltr ? x : width - x - w;
          x += w + _gap;
          return Rect.fromLTWH(left, y, w, _height);
        }

        _Label count(int n) =>
            ('+$n', counter, scaler, direction, locale, width);

        // Keep the longest prefix leaving room for +N, unless everything fits.
        for (final tag in tags) {
          final _Label label = (
            tag.name,
            style.copyWith(color: Color(tag.color).withValues(alpha: 0.95)),
            scaler,
            direction,
            locale,
            (width - TagChip.compactInsets).clamp(0.0, width),
          );
          final w = (label.painter.width + TagChip.compactInsets).clamp(
            0.0,
            width,
          );
          final rect = place(w);
          if (y > _height + _gap) break;
          cells.add((label: label, rect: rect, tag: tag));
          final remaining = tags.length - cells.length;
          if (remaining == 0 ||
              y == 0 ||
              x + count(remaining).painter.width <= width) {
            best = (count: cells.length, x: x, y: y);
          }
        }
        if (best.count < tags.length) {
          cells.length = best.count;
          x = best.x;
          y = best.y;
          final label = count(tags.length - best.count);
          cells.add((
            label: label,
            rect: place(label.painter.width),
            tag: null,
          ));
        }
        final painter = _TagPainter(cells, onTap);
        return GestureDetector(
          excludeFromSemantics: true,
          onTapUp: onTap == null
              ? null
              : (event) {
                  final tag = painter.tagAt(event.localPosition);
                  if (tag != null) onTap?.call(tag);
                },
          child: CustomPaint(size: Size(width, y + _height), painter: painter),
        );
      },
    );
  }
}

typedef _Cell = ({_Label label, Rect rect, MangaTag? tag});

// Cache the paragraph used for both measurement and painting. Cells store
// only the key, so eviction never leaves a painter using disposed resources.
typedef _Label = (
  String,
  TextStyle,
  TextScaler,
  TextDirection,
  Locale?,
  double,
);

extension on _Label {
  static final _cache = <_Label, TextPainter>{};

  TextPainter get painter {
    final cached = _cache[this];
    if (cached != null) return cached;
    if (_cache.length >= 512) _cache.remove(_cache.keys.first)!.dispose();
    return _cache[this] = TextPainter(
      text: TextSpan(text: $1, style: $2),
      textScaler: $3,
      textDirection: $4,
      locale: $5,
      maxLines: 1,
      ellipsis: '…',
      strutStyle: $2.fontSize == TagChip.compactStyle.fontSize
          ? const StrutStyle(
              fontSize: 10,
              height: 1,
              leading: 0,
              forceStrutHeight: true,
            )
          : null,
    )..layout(maxWidth: $6);
  }
}

class _TagPainter extends CustomPainter {
  _TagPainter(this.cells, this.onTap);
  final List<_Cell> cells;
  final ValueChanged<MangaTag>? onTap;

  MangaTag? tagAt(Offset position) {
    for (final cell in cells) {
      if (cell.rect.contains(position)) return cell.tag;
    }
    return null;
  }

  @override
  bool hitTest(Offset position) => tagAt(position) != null;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final cell in cells) {
      final tag = cell.tag;
      final rect = cell.rect;
      if (tag != null) {
        final color = Color(tag.color);
        final pill = RRect.fromRectAndRadius(
          rect,
          const Radius.circular(999),
        ).scaleRadii();
        canvas.drawRRect(pill, paint..color = color.withValues(alpha: 0.18));
        canvas.drawDRRect(
          pill,
          pill.deflate(1),
          paint..color = color.withValues(alpha: 0.55),
        );
      }
      final text = cell.label.painter;
      final origin = rect.center - text.size.center(Offset.zero);
      text.paint(canvas, origin.translate(0, tag == null ? 0 : 0.5));
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (_) => [
        for (final cell in cells)
          CustomPainterSemantics(
            rect: cell.rect,
            properties: SemanticsProperties(
              label: cell.label.$1,
              textDirection: cell.label.$4,
              onTap: cell.tag == null || onTap == null
                  ? null
                  : () => onTap!(cell.tag!),
            ),
          ),
      ];

  @override
  bool shouldRepaint(_TagPainter oldDelegate) => true;
}
