import 'package:flutter/material.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/ui/layout/grid/components/grid_cover_image.dart';
import 'package:manga_reader/ui/layout/grid/grid_layout.dart';

class MangaGridCard extends StatelessWidget {
  final Manga manga;
  final double width;
  final GestureTapCallback? onTap;
  final GestureLongPressCallback? onLongPress;
  final VoidCallback? onAuthorTap;
  final bool selecting;

  const MangaGridCard({
    super.key,
    required this.manga,
    required this.width,
    this.onTap,
    this.onLongPress,
    this.onAuthorTap,
    this.selecting = false,
  });

  @override
  Widget build(BuildContext context) {
    final h = GridLayout.coverHeight(width);
    final line = Theme.of(context).dividerColor;
    final showAuthor = _showAuthor();
    final title = manga.displayTitle(showOriginalName: _showOriginal());
    final mute = Theme.of(context).brightness == Brightness.dark
        ? UiConfig.muteDark
        : UiConfig.mute;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: line),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: width,
                  height: h,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      GridCoverImage(
                        path: manga.cover.path,
                        url: manga.cover.url,
                        headers: manga.cover.headers,
                        width: width,
                        height: h,
                      ),
                      _pageBadge(),
                      _titleOverlay(h, title),
                    ],
                  ),
                ),
              ),
            ),
            if (showAuthor) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: GestureDetector(
                  onTap: selecting ? onTap : (onAuthorTap ?? onTap),
                  child: SizedBox(
                    height: 16,
                    width: width - 8,
                    child: Text(
                      manga.authorName ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: mute,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool _showAuthor() {
    try {
      return metadataSetting.showAuthor.value;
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

  Widget _pageBadge() {
    return Positioned(
      top: 8,
      left: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0x990F1419),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Text(
            AppStrings.pageCountP(manga.pageCount),
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 0.4,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _titleOverlay(double height, String title) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        height: height * 0.26,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Color(0xCC000000)],
          ),
        ),
        alignment: Alignment.bottomLeft,
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
        child: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white,
            fontWeight: FontWeight.w500,
            height: 1.3,
          ),
        ),
      ),
    );
  }
}
