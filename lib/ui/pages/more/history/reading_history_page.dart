import 'dart:io';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';
import 'package:manga_reader/ui/widgets/empty_state.dart';

import 'reading_history_page_controller.dart';

class ReadingHistoryPage extends StatelessWidget {
  const ReadingHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReadingHistoryPageController());
    final state = controller.state;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.readingHistory),
        centerTitle: false,
      ),
      body: GetBuilder<ReadingHistoryPageController>(
        id: ReadingHistoryPageController.bodyId,
        builder: (_) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.historyItems.isEmpty) {
            return const EmptyState(
              icon: Icons.history_rounded,
              title: AppStrings.noHistory,
              subtitle: AppStrings.noHistorySubtitle,
            );
          }
          return ListView.builder(
            itemCount: state.historyItems.length,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
            itemBuilder: (context, index) {
              final manga = state.historyItems[index];
              return InkWell(
                onTap: () => controller.openManga(manga),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: .circular(8),
                          child: SizedBox(
                            width: 54,
                            height: 76,
                            child: _buildCover(manga.cover.path),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              Text(
                                manga.title,
                                maxLines: 2,
                                overflow: .ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _buildSubtitle(manga),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: UiConfig.mute,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCover(String? coverPath) {
    if (coverPath != null && File(coverPath).existsSync()) {
      return ExtendedImage.file(
        File(coverPath),
        fit: .cover,
        width: 54,
        height: 76,
        cacheWidth: 162,
        clearMemoryCacheIfFailed: true,
        loadStateChanged: (state) {
          return switch (state.extendedImageLoadState) {
            LoadState.loading =>
              Container(color: UiConfig.chip),
            LoadState.completed =>
              ExtendedRawImage(image: state.extendedImageInfo?.image, fit: .cover),
            LoadState.failed =>
              Container(
                color: UiConfig.chip,
                child: const Icon(Icons.broken_image_rounded, color: UiConfig.mute, size: 28),
              ),
          };
        },
      );
    }
    return Container(
      color: UiConfig.chip,
      child: const Center(child: AppIcon(AppIcons.book, color: UiConfig.mute, size: 22)),
    );
  }

  String _buildSubtitle(Manga manga) {
    final timeStr = manga.lastReadTime != null
        ? '${manga.lastReadTime!.year}-${manga.lastReadTime!.month.toString().padLeft(2, '0')}-${manga.lastReadTime!.day.toString().padLeft(2, '0')} ${manga.lastReadTime!.hour.toString().padLeft(2, '0')}:${manga.lastReadTime!.minute.toString().padLeft(2, '0')}'
        : '';
    return AppStrings.historySubtitle(timeStr, manga.lastReadPage + 1, manga.pageCount);
  }
}
