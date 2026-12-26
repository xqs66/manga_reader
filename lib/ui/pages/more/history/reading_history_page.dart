import 'dart:io';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/manga.dart';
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
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemBuilder: (context, index) {
              final manga = state.historyItems[index];
              return ListTile(
                onTap: () => controller.openManga(manga),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 52,
                    height: 72,
                    child: _buildCover(manga.cover.path),
                  ),
                ),
                title: Text(
                  manga.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    _buildSubtitle(manga),
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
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
        fit: BoxFit.cover,
        width: 52,
        height: 72,
        cacheWidth: 150,
        clearMemoryCacheIfFailed: true,
        loadStateChanged: (state) {
          return switch (state.extendedImageLoadState) {
            LoadState.loading =>
              Container(color: Colors.grey.shade200),
            LoadState.completed =>
              ExtendedRawImage(image: state.extendedImageInfo?.image, fit: BoxFit.cover),
            LoadState.failed =>
              Container(
                color: Colors.grey.shade200,
                child: Icon(Icons.broken_image_rounded, color: Colors.grey.shade400, size: 28),
              ),
          };
        },
      );
    }
    return Container(
      color: Colors.grey.shade200,
      child: Icon(Icons.book_rounded, color: Colors.grey.shade400, size: 28),
    );
  }

  String _buildSubtitle(Manga manga) {
    final timeStr = manga.lastReadTime != null
        ? '${manga.lastReadTime!.year}-${manga.lastReadTime!.month.toString().padLeft(2, '0')}-${manga.lastReadTime!.day.toString().padLeft(2, '0')} ${manga.lastReadTime!.hour.toString().padLeft(2, '0')}:${manga.lastReadTime!.minute.toString().padLeft(2, '0')}'
        : '';
    return AppStrings.historySubtitle(timeStr, manga.lastReadPage + 1, manga.pageCount);
  }
}
