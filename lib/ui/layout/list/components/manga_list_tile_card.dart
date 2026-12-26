import 'dart:io';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/extensions/widget_ext.dart';
import 'package:manga_reader/core/utils/file_util.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/ui/widgets/loading_widget.dart';
import 'package:manga_reader/ui/widgets/tag_chip.dart';

class MangaListTileCard extends StatelessWidget {
  final Manga manga;
  final ActionPane? endActionPane;
  final bool buildCover;
  final void Function()? onTap;
  final void Function()? onLongPressed;
  final VoidCallback? onAuthorTap;
  final void Function(MangaTag tag)? onTagTap;
  final bool selecting;

  const MangaListTileCard({
    super.key,
    required this.manga,
    this.endActionPane,
    this.onTap,
    this.buildCover = true,
    this.onLongPressed,
    this.onAuthorTap,
    this.onTagTap,
    this.selecting = false,
  });

  static const _coverW = 54.0;
  static const _coverH = 76.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPressed,
      child: Slidable(
        endActionPane: endActionPane,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Theme.of(context).dividerColor),
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: UiConfig.mangaListCardHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                crossAxisAlignment: .start,
                children: [
                  _buildCoverImage(manga.cover),
                  const SizedBox(width: 14),
                  Expanded(child: _buildMangaInfo(context)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCoverImage(LocalImage cover) {
    if (!buildCover) {
      return const SizedBox(width: _coverW, height: _coverH);
    }
    final child = cover.isRemote
        ? ExtendedImage.network(
            cover.url!,
            headers: cover.headers,
            fit: BoxFit.cover,
            width: _coverW,
            height: _coverH,
            cacheWidth: 162,
            clearMemoryCacheIfFailed: true,
            loadStateChanged: (state) {
              switch (state.extendedImageLoadState) {
                case LoadState.loading:
                  return const LoadingWidget(width: _coverW, height: _coverH);
                case LoadState.completed:
                  return ExtendedRawImage(
                    image: state.extendedImageInfo?.image,
                    fit: BoxFit.cover,
                  ).fadeIn();
                case LoadState.failed:
                  return const Icon(Icons.broken_image_rounded);
              }
            },
          )
        : ExtendedImage.file(
            File(cover.path!),
            fit: BoxFit.cover,
            width: _coverW,
            height: _coverH,
            cacheWidth: 162,
            clearMemoryCacheIfFailed: true,
            loadStateChanged: (state) {
              switch (state.extendedImageLoadState) {
                case LoadState.loading:
                  return const LoadingWidget(width: _coverW, height: _coverH);
                case LoadState.completed:
                  return ExtendedRawImage(
                    image: state.extendedImageInfo?.image,
                    fit: BoxFit.cover,
                  ).fadeIn();
                case LoadState.failed:
                  return const Icon(Icons.broken_image_rounded);
              }
            },
          );
    return ClipRRect(borderRadius: BorderRadius.circular(8), child: child);
  }

  Widget _buildMangaInfo(BuildContext context) {
    final showTagRow = _hasVisibleTags();
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _coverH),
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisAlignment: .spaceBetween,
        children: [
          _buildTitle(maxLines: showTagRow ? 1 : 2),
          if (showTagRow) _buildTags(),
          _buildInfoFooter(context),
        ],
      ),
    );
  }

  bool _hasVisibleTags() {
    if (!_showTags()) return false;
    final tags = manga.metadata?.tags;
    return tags != null && tags.isNotEmpty;
  }

  bool _showAuthor() {
    try {
      return metadataSetting.showAuthor.value;
    } catch (_) {
      return true;
    }
  }

  bool _showTags() {
    try {
      return metadataSetting.showListTags.value;
    } catch (_) {
      return true;
    }
  }

  bool _showOriginal() {
    try {
      return metadataSetting.showOriginalName;
    } catch (_) {
      return false;
    }
  }

  Widget _buildTitle({required int maxLines}) {
    return Text(
      manga.displayTitle(showOriginalName: _showOriginal()),
      maxLines: maxLines,
      overflow: .ellipsis,
      textAlign: .start,
      style: const TextStyle(fontSize: 15, fontWeight: .w700, height: 1.3),
    );
  }

  Widget _buildInfoFooter(BuildContext context) {
    final mute = Theme.of(context).brightness == Brightness.dark
        ? UiConfig.muteDark
        : UiConfig.mute;
    final author = manga.authorName;
    final style = UiConfig.listTileSubtitleStyle.copyWith(height: 1.2);
    final muteStyle = style.copyWith(color: mute);
    return Row(
      crossAxisAlignment: .center,
      children: [
        Expanded(
          child: Row(
            children: [
              if (_showAuthor() && author != null && author.isNotEmpty) ...[
                Flexible(
                  child: GestureDetector(
                    onTap: selecting ? onTap : (onAuthorTap ?? onTap),
                    child: Text(
                      author,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: muteStyle,
                      strutStyle: _footerStrut,
                    ),
                  ),
                ),
                Text(' · ', style: muteStyle, strutStyle: _footerStrut),
              ],
              Text(
                AppStrings.pageCountP(manga.pageCount),
                style: style,
                strutStyle: _footerStrut,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          FileUtil.formatFileSize(manga.size),
          style: style,
          strutStyle: _footerStrut,
        ),
      ],
    );
  }

  static const _footerStrut = StrutStyle(
    fontSize: 12,
    height: 1.2,
    leading: 0,
    forceStrutHeight: true,
  );

  Widget _buildTags() {
    final tags = manga.metadata?.tags ?? const <MangaTag>[];
    return LayoutBuilder(
      builder: (context, constraints) {
        final packed = _packTags(tags, constraints.maxWidth);
        return Wrap(
          spacing: _tagSpacing,
          runSpacing: _tagRunSpacing,
          children: [
            for (final tag in packed.visible)
              TagChip(
                tag: tag,
                compact: true,
                onTap: selecting ? onTap : () => onTagTap?.call(tag),
              ),
            if (packed.extra > 0)
              SizedBox(
                height: TagChip.compactHeight,
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    '+${packed.extra}',
                    style: UiConfig.listTileSubtitleStyle,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  ({List<MangaTag> visible, int extra}) _packTags(
    List<MangaTag> tags,
    double maxWidth,
  ) {
    if (_tagRows(tags, maxWidth, extra: 0) <= _maxTagRows) {
      return (visible: tags, extra: 0);
    }
    for (var count = tags.length - 1; count >= 0; count--) {
      final extra = tags.length - count;
      if (_tagRows(tags.take(count).toList(), maxWidth, extra: extra) <=
          _maxTagRows) {
        return (visible: tags.take(count).toList(), extra: extra);
      }
    }
    return (visible: const [], extra: tags.length);
  }

  int _tagRows(List<MangaTag> tags, double maxWidth, {required int extra}) {
    final widths = [
      for (final tag in tags) _compactChipWidth(tag.name),
      if (extra > 0) _extraWidth(extra),
    ];
    if (widths.isEmpty) return 0;
    var rows = 1;
    var used = 0.0;
    for (final width in widths) {
      if (used > 0 && used + _tagSpacing + width > maxWidth) {
        rows++;
        used = width;
      } else {
        used += (used > 0 ? _tagSpacing : 0) + width;
      }
    }
    return rows;
  }

  double _compactChipWidth(String name) {
    final painter = TextPainter(
      text: TextSpan(
        text: name,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: .w600,
          height: 1,
        ),
      ),
      textDirection: .ltr,
      maxLines: 1,
    )..layout();
    return painter.width + 14;
  }

  double _extraWidth(int extra) {
    final painter = TextPainter(
      text: TextSpan(
        text: '+$extra',
        style: UiConfig.listTileSubtitleStyle,
      ),
      textDirection: .ltr,
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  static const _tagSpacing = 4.0;
  static const _tagRunSpacing = 4.0;
  static const _maxTagRows = 2;
}
