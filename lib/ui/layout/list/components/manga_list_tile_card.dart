import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/utils/file_util.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/ui/layout/list/components/manga_list_tags.dart';
import 'package:manga_reader/ui/widgets/cover_image.dart';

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

  static const _vPad = 12.0;
  static const _coverH = UiConfig.mangaListCardHeight - _vPad * 2;
  static const _coverW = _coverH * 54 / 76;
  static const _sectionGap = 8.0;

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
              padding: const EdgeInsets.symmetric(vertical: _vPad),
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CoverImage(
        listTile: true,
        path: cover.path,
        url: cover.url,
        headers: cover.headers,
        width: _coverW,
        height: _coverH,
      ),
    );
  }

  Widget _buildMangaInfo(BuildContext context) {
    final showTagRow = _hasVisibleTags();
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _coverH),
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisAlignment: showTagRow ? .start : .spaceBetween,
        children: [
          _buildTitle(maxLines: showTagRow ? 1 : 2),
          if (showTagRow) ...[
            const SizedBox(height: _sectionGap),
            MangaListTags(
              tags: manga.metadata!.tags,
              onTap: selecting ? (_) => onTap?.call() : onTagTap,
            ),
            const SizedBox(height: _sectionGap),
          ],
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
}
