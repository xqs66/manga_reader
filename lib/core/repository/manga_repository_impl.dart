import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:get/get.dart' hide Value;
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/core/repository/manga_repository.dart';
import 'package:manga_reader/database/dao/group_dao.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/service/metadata_sync_service.dart';
import 'package:manga_reader/database/database.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/service/base/service_lifecircle_bean.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/constants/constants.dart';
import 'package:manga_reader/core/utils/log_util.dart';

final mangaRepo = MangaRepositoryImpl(localMangaService);

class MangaRepositoryImpl with ServiceBeanMixin implements MangaRepository, ServiceLifeCircleBean {
  final LocalMangaService _service;

  MangaRepositoryImpl(this._service);

  @override
  bool get isReadOnly => false;

  @override
  List<ServiceLifeCircleBean> get initDependencies => [localMangaService];

  @override
  Future<void> doInit() async {
    Get.put<MangaRepository>(this);
  }

  @override
  Future<void> doAfterReady() async {}

  Future<Result<T>> _guard<T>(Future<T> Function() fn, String errorMsg) async {
    try {
      final value = await fn();
      return Ok(value);
    } catch (e) {
      LogUtil.e(errorMsg, error: e);
      return Err(errorMsg, e);
    }
  }

  Future<Result<T>> _guardResult<T>(
    Future<Result<T>> Function() fn,
    String errorMsg,
  ) async {
    try {
      return await fn();
    } catch (e) {
      LogUtil.e(errorMsg, error: e);
      return Err(errorMsg, e);
    }
  }

  @override
  Future<Result<List<Manga>>> loadMangasInDir(Directory dir) =>
      _guard(() => _service.loadMangasInDir(dir), AppStrings.loadMangasFailed);

  @override
  Future<Result<Manga>> loadManga(Directory dirOfManga) =>
      _guard(() async {
        final manga = await _service.loadManga(dirOfManga);
        if (manga == null) throw Exception(AppStrings.noMangaInDir);
        return manga;
      }, AppStrings.loadMangasFailed);

  @override
  Future<Result<Manga?>> tryLoadManga(Directory dirOfManga) =>
      _guard(() => _service.loadManga(dirOfManga), AppStrings.loadMangasFailed);

  @override
  Future<Result<RenamedManga>> renameManga(
    Manga manga, String name, List<LocalImage> images,
  ) => _guardResult(
        () => _service.renameManga(manga, name, images),
        AppStrings.renameLocalFailed,
      );

  @override
  List<LocalImage> getMangaImages(Manga manga) => _service.getMangaImages(manga);

  @override
  Future<List<LocalImage>> getMangaImagesAsync(Manga manga) =>
      _service.getMangaImagesAsync(manga);

  @override
  Future<Result<List<Manga>>> getMangasForPath(String path) =>
      _guard(() => Future.value(_service.settingPath2Mangas[path] ?? []), AppStrings.fetchMangasFailed);

  @override
  Future<Result<void>> refreshMangasInDir(Directory dir) =>
      _guard(() => _service.refreshMangasInDir(dir), AppStrings.refreshFailed);

  @override
  bool hasCachedDirectory(String path) =>
      _service.settingPath2Mangas.containsKey(path);

  @override
  List<Manga> cachedMangas(String path) =>
      _service.settingPath2Mangas[path] ?? [];

  @override
  void replaceCachedMangas(String path, List<Manga> mangas) {
    _service.settingPath2Mangas[path] = mangas;
  }

  @override
  void shuffleCachedMangas(String path) {
    _service.settingPath2Mangas[path]?.shuffle();
  }

  @override
  int cachedMangaCount(String path) =>
      _service.settingPath2Mangas[path]?.length ?? 0;

  @override
  Future<Result<Manga>> mergeMangas(
    List<Manga> mangas,
    Directory output, {
    int imageNameStartFrom = 0,
    bool outputAsZip = false,
    void Function(int current, int total)? onProgress,
  }) =>
      _guard(() async {
        final result = await _service.mergeMangas(
          mangas, output,
          imageNameStartFrom: imageNameStartFrom,
          outputAsZip: outputAsZip,
          onProgress: onProgress,
        );
        if (result == null) throw Exception(AppStrings.mergeFailedEmptyOutput);
        try {
          final inherited = await metadataRepo.inheritMergedTags(
            targetId: result.id.value,
            sourceIds: mangas.map((m) => m.id.value).toList(),
          );
          if (inherited is Err<void>) {
            throw Exception(inherited.message);
          }
          await metadataSyncService.recognizeIds(
            [result.id.value],
            fillBlanksOnly: true,
          );
          final attached = await metadataRepo.attachMetadata([result]);
          if (attached is! Ok<List<Manga>>) {
            throw Exception(
              attached.errMessage ?? AppStrings.attachMetadataFailed,
            );
          }
          return attached.value.first;
        } catch (_) {
          await _service.deleteManga(result, showToast: false);
          rethrow;
        }
      }, AppStrings.mergeFailed);

  @override
  Future<Result<void>> deleteManga(Manga manga) =>
      _guard(() => _service.deleteManga(manga), AppStrings.deleteMangaFailed);

  @override
  Future<Result<void>> deleteMangas(
    List<Manga> mangas, {
    bool showToast = true,
  }) =>
      _guard(
        () => _service.deleteMangas(mangas, showToast: showToast),
        AppStrings.batchDeleteMangaFailed,
      );

  @override
  Future<Result<void>> deleteImage(LocalImage image) =>
      _guard(() => _service.deleteImage(image), AppStrings.deleteImageFailed);

  @override
  Future<Result<List<GroupInfo>>> fetchGroups(String parentPath) =>
      _guard(() async {
        final groups = await GroupDao.selectAllGroups(parentPath);
        return groups
            .map((g) => GroupInfo(name: g.groupName, isExpanded: g.isExpanded))
            .toList();
      }, AppStrings.loadGroupsFailed);

  @override
  Future<Result<void>> updateGroupExpand(String name, String parentPath, bool isExpanded) =>
      _guard(() => GroupDao.updateGroup(
          name, parentPath, GroupCompanion(isExpanded: Value(isExpanded))), AppStrings.updateGroupStateFailed);

  @override
  Future<Result<void>> addGroup(String name, String parentPath) =>
      _guard(() => GroupDao.insertGroup(name, parentPath), AppStrings.addGroupFailed);

  @override
  Future<Result<void>> removeGroup(String name, String parentPath) =>
      _guard(() => GroupDao.deleteGroup(name, parentPath), AppStrings.deleteGroupFailed);

  @override
  Future<Result<void>> moveMangasToGroup(Set<MangaId> mangaIds, String groupName) =>
      _guard(() => MangaDao.updateMangas(
          mangaIds
              .map((id) => MangaCompanion(id: Value(id.value), groupName: Value(groupName)))
              .toList()), AppStrings.moveGroupFailed);

  @override
  Future<Result<void>> resetMangasToDefaultGroup(String groupName, String? path) =>
      _guard(() {
        final mangas = path != null ? _service.settingPath2Mangas[path] ?? [] : [];
        return MangaDao.updateMangas(
          mangas
              .where((m) => m.groupName == groupName)
              .map((m) => MangaCompanion(id: Value(m.id.value), groupName: Value(Constants.defaultGroupName)))
              .toList(),
        );
      }, AppStrings.resetGroupFailed);

  @override
  Future<void> updateMangaReadProgress(MangaId id, int lastReadPage) async {
    try {
      await MangaDao.saveProgress(id.value, lastReadPage, DateTime.now());
    } catch (e) {
      LogUtil.e(AppStrings.saveProgressFailed, error: e);
    }
  }

  @override
  Future<Result<List<Manga>>> getReadingHistory({int limit = 100}) =>
      _guard(() async {
        final records = await MangaDao.getRecentlyReadMangas(limit: limit);
        final attached = await metadataRepo.attachMetadata(
          records.map(_toManga).toList(),
        );
        if (attached is Ok<List<Manga>>) return attached.value;
        throw Exception(attached.errMessage ?? AppStrings.attachMetadataFailed);
      }, AppStrings.loadHistoryFailed);

  @override
  Future<Result<ReadingStats>> getReadingStats() =>
      _guard(() => MangaDao.getReadingStats(), AppStrings.loadStatsFailed);

  Manga _toManga(MangaData r) {
    return Manga(
      id: MangaId(r.id),
      path: r.id, // fallback; history entries don't need path for navigation
      title: r.title,
      pageCount: r.pageCount,
      size: r.size,
      lastReadPage: r.lastReadPage,
      lastReadTime: r.lastReadTime,
      groupName: r.groupName,
      cover: LocalImage(path: r.coverPath.isNotEmpty ? r.coverPath : null),
    );
  }
}
