import 'dart:io';

import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/manga_repository.dart';
import 'package:manga_reader/core/utils/log_util.dart';
import 'package:manga_reader/service/lan_client_service.dart';

/// Repository implementation that fetches manga data from a remote LAN server.
///
/// Implements [MangaRepository] so existing Controllers and Pages work
/// unchanged after switching the repository instance.
class RemoteMangaRepository implements MangaRepository {
  final LanClientService _client;
  Future<void> _pendingProgress = Future.value();

  RemoteMangaRepository(this._client);

  @override
  bool get isReadOnly => true;

  // ── Helpers ──

  Future<Result<T>> _guard<T>(Future<T> Function() fn, String errorMsg) async {
    try {
      final value = await fn();
      return Ok(value);
    } catch (e) {
      LogUtil.e(errorMsg, error: e);
      return Err(errorMsg, e);
    }
  }

  Result<T> _unsupported<T>(String operation) =>
      Err(AppStrings.remoteUnsupported(operation));

  // ── Read operations ──

  @override
  Future<Result<List<Manga>>> loadMangasInDir(Directory dir) async =>
      _guard(() async {
        // Returning to the shelf can happen before the final PUT completes.
        await _pendingProgress;
        final result = await _client.fetchMangas(dir.path);
        return result.mangas;
      }, AppStrings.loadRemoteMangasFailed);

  @override
  Future<Result<Manga>> loadManga(Directory dirOfManga) async =>
      _guard(() => _client.fetchMangaDetail(
          MangaId.fromPath(dirOfManga.path).value), AppStrings.loadRemoteMangasFailed);

  @override
  Future<Result<Manga?>> tryLoadManga(Directory dirOfManga) async {
    try {
      final manga = await _client.fetchMangaDetail(
          MangaId.fromPath(dirOfManga.path).value);
      return Ok(manga);
    } catch (e) {
      return const Ok(null);
    }
  }

  @override
  List<LocalImage> getMangaImages(Manga manga) {
    return List.generate(manga.pageCount, (i) => LocalImage(
          url: '${_client.baseUrl}/api/v1/mangas/${manga.id.value}/pages/$i',
          headers: _client.authHeaders,
        ));
  }

  @override
  Future<List<LocalImage>> getMangaImagesAsync(Manga manga) async {
    // Try to fetch actual page count from server, fall back to manga.pageCount
    try {
      final count = await _client.fetchPageCount(manga.id.value);
      if (count > 0) return getMangaImages(manga.copyWith(pageCount: count));
    } catch (_) {
      // Use manga.pageCount from metadata
    }
    return getMangaImages(manga);
  }

  @override
  Future<Result<List<Manga>>> getMangasForPath(String path) async =>
      _guard(() async {
        final result = await _client.fetchMangas(path);
        return result.mangas;
      }, AppStrings.fetchRemoteMangasFailed);

  @override
  Future<Result<void>> refreshMangasInDir(Directory dir) async =>
      _guard(() async {
        await _client.fetchMangas(dir.path);
        // Data is fresh from server — nothing to persist locally in Phase 1
      }, AppStrings.refreshRemoteFailed);

  @override
  Future<void> updateMangaReadProgress(MangaId id, int lastReadPage) {
    _pendingProgress = _pendingProgress.then((_) => _saveProgress(id, lastReadPage));
    return _pendingProgress;
  }

  Future<void> _saveProgress(MangaId id, int lastReadPage) async {
    try {
      await _client.updateProgress(id.value, lastReadPage);
    } catch (e) {
      LogUtil.e(AppStrings.syncProgressFailed, error: e);
    }
  }

  @override
  Future<Result<List<Manga>>> getReadingHistory({int limit = 100}) async =>
      _guard(() async => <Manga>[], AppStrings.loadHistoryFailed);

  @override
  Future<Result<ReadingStats>> getReadingStats() async =>
      _guard(() async => const ReadingStats(
            todayCount: 0, weekCount: 0,
            totalReadCount: 0, totalMangaCount: 0,
          ), AppStrings.loadStatsFailed);

  @override
  Future<Result<List<GroupInfo>>> fetchGroups(String parentPath) async =>
      _guard(() async {
        final result = await _client.fetchMangas(parentPath);
        // Extract unique groups from manga list
        final groupNames = result.mangas
            .map((m) => m.groupName)
            .toSet()
            .toList();
        return groupNames
            .map((name) => GroupInfo(name: name, isExpanded: true))
            .toList();
      }, AppStrings.fetchRemoteGroupsFailed);

  // ── Unsupported write operations ──

  @override
  Future<Result<Manga>> mergeMangas(
    List<Manga> mangas,
    Directory output, {
    int imageNameStartFrom = 0,
    bool outputAsZip = false,
    void Function(int current, int total)? onProgress,
  }) async =>
      _unsupported(AppStrings.mergeManga);

  @override
  Future<Result<void>> deleteManga(Manga manga) async =>
      _unsupported(AppStrings.deleteManga);

  @override
  Future<Result<void>> deleteMangas(
    List<Manga> mangas, {
    bool showToast = true,
  }) async =>
      _unsupported(AppStrings.batchDeleteManga);

  @override
  Future<Result<void>> deleteImage(LocalImage image) async =>
      _unsupported(AppStrings.deleteImage);

  @override
  Future<Result<void>> addGroup(String name, String parentPath) async =>
      _unsupported(AppStrings.createGroup);

  @override
  Future<Result<void>> removeGroup(String name, String parentPath) async =>
      _unsupported(AppStrings.deleteGroup);

  @override
  Future<Result<void>> updateGroupExpand(
    String name,
    String parentPath,
    bool isExpanded,
  ) async =>
      _unsupported(AppStrings.updateGroupState);

  @override
  Future<Result<void>> moveMangasToGroup(
    Set<MangaId> mangaIds,
    String groupName,
  ) async =>
      _unsupported(AppStrings.moveGroup);

  @override
  Future<Result<void>> resetMangasToDefaultGroup(
    String groupName,
    String? path,
  ) async =>
      _unsupported(AppStrings.resetGroup);
}
