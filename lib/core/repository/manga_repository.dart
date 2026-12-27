import 'dart:io';

import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_id.dart';

typedef RenamedManga = ({Manga manga, List<LocalImage> images});

class GroupInfo {
  final String name;
  final bool isExpanded;
  const GroupInfo({required this.name, required this.isExpanded});
}

/// Abstract contract for manga data operations.
///
/// Controllers depend on this interface, never on concrete implementations
/// or on [LocalMangaService] directly. Every method that can fail returns
/// a [Result] so callers cannot ignore the error case.
abstract class MangaRepository {
  /// Whether this repository is read-only (e.g. remote LAN access).
  /// UI uses this to hide or disable write operations.
  bool get isReadOnly => false;

  Future<Result<List<Manga>>> loadMangasInDir(Directory dir);

  Future<Result<Manga>> loadManga(Directory dirOfManga);
  Future<Result<Manga?>> tryLoadManga(Directory dirOfManga);

  Future<Result<RenamedManga>> renameManga(
    Manga manga, String name, List<LocalImage> images,
  );

  List<LocalImage> getMangaImages(Manga manga);
  Future<List<LocalImage>> getMangaImagesAsync(Manga manga);

  Future<Result<List<Manga>>> getMangasForPath(String path);
  Future<Result<void>> refreshMangasInDir(Directory dir);

  bool hasCachedDirectory(String path);
  List<Manga> cachedMangas(String path);
  void replaceCachedMangas(String path, List<Manga> mangas);
  void shuffleCachedMangas(String path);
  int cachedMangaCount(String path);

  Future<Result<Manga>> mergeMangas(
    List<Manga> mangas,
    Directory output, {
    int imageNameStartFrom = 0,
    bool outputAsZip = false,
    void Function(int current, int total)? onProgress,
  });

  Future<Result<void>> deleteManga(Manga manga);
  Future<Result<void>> deleteMangas(List<Manga> mangas, {bool showToast = true});
  Future<Result<void>> deleteImage(LocalImage image);

  Future<Result<List<GroupInfo>>> fetchGroups(String parentPath);
  Future<Result<void>> addGroup(String name, String parentPath);
  Future<Result<void>> removeGroup(String name, String parentPath);
  Future<Result<void>> updateGroupExpand(String name, String parentPath, bool isExpanded);
  Future<Result<void>> moveMangasToGroup(Set<MangaId> mangaIds, String groupName);
  Future<Result<void>> resetMangasToDefaultGroup(String groupName, String? path);

  Future<void> updateMangaReadProgress(MangaId id, int lastReadPage);

  Future<Result<List<Manga>>> getReadingHistory({int limit = 100});
  Future<Result<ReadingStats>> getReadingStats();
}

class ReadingStats {
  final int todayCount;
  final int weekCount;
  final int totalReadCount;
  final int totalMangaCount;
  final DateTime? mostRecentReadTime;

  const ReadingStats({
    required this.todayCount,
    required this.weekCount,
    required this.totalReadCount,
    required this.totalMangaCount,
    this.mostRecentReadTime,
  });
}
