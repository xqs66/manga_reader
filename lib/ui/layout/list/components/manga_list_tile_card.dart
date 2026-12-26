import 'dart:io';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/extensions/widget_ext.dart';
import 'package:manga_reader/ui/widgets/loading_widget.dart';

import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/core/utils/file_util.dart';

class MangaListTileCard extends StatelessWidget {
  final Manga manga;
  final ActionPane? endActionPane;
  final bool buildCover;
  final void Function()? onTap;
  final void Function()? onLongPressed;

  const MangaListTileCard({
    super.key,
    required this.manga,
    this.endActionPane,
    this.onTap,
    this.buildCover = true,
    this.onLongPressed,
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
          child: SizedBox(
            height: UiConfig.mangaListCardHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  _buildCoverImage(manga.cover),
                  const SizedBox(width: 14),
                  Expanded(child: _buildMangaInfo()),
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
            fit: .cover,
            width: _coverW,
            height: _coverH,
            cacheWidth: 162,
            clearMemoryCacheIfFailed: true,
            loadStateChanged: (state) {
              switch (state.extendedImageLoadState) {
                case .loading:
                  return const LoadingWidget(width: _coverW, height: _coverH);
                case .completed:
                  return ExtendedRawImage(
                    image: state.extendedImageInfo?.image,
                    fit: .cover,
                  ).fadeIn();
                case .failed:
                  return const Icon(Icons.broken_image_rounded);
              }
            },
          )
        : ExtendedImage.file(
            File(cover.path!),
            fit: .cover,
            width: _coverW,
            height: _coverH,
            cacheWidth: 162,
            clearMemoryCacheIfFailed: true,
            loadStateChanged: (state) {
              switch (state.extendedImageLoadState) {
                case .loading:
                  return const LoadingWidget(width: _coverW, height: _coverH);
                case .completed:
                  return ExtendedRawImage(
                    image: state.extendedImageInfo?.image,
                    fit: .cover,
                  ).fadeIn();
                case .failed:
                  return const Icon(Icons.broken_image_rounded);
              }
            },
          );
    return ClipRRect(borderRadius: .circular(8), child: child);
  }

  Widget _buildMangaInfo() {
    return Column(
      crossAxisAlignment: .start,
      mainAxisAlignment: .spaceBetween,
      children: [
        _buildTitle(),
        _buildInfoFooter(),
      ],
    );
  }

  Widget _buildTitle() {
    return Text(
      manga.title,
      maxLines: 2,
      overflow: .ellipsis,
      textAlign: .start,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.3),
    );
  }

  Widget _buildInfoFooter() {
    return Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        Text(AppStrings.pageCountP(manga.pageCount), style: UiConfig.listTileSubtitleStyle),
        Text(
          FileUtil.formatFileSize(manga.size),
          style: UiConfig.listTileSubtitleStyle,
        ),
      ],
    );
  }
}
