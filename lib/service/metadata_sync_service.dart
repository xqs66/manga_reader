import 'package:flutter/foundation.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/constants/author_rule_defaults.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/core/utils/log_util.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/recognition_preview.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/service/author_recognition_service.dart';
import 'package:manga_reader/service/base/service_lifecircle_bean.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/settings/path_setting.dart';

export 'package:manga_reader/models/recognition_preview.dart';

final metadataSyncService = MetadataSyncService();

class MetadataSyncService
    with ServiceBeanMixin
    implements ServiceLifeCircleBean {
  ValueNotifier<String?> get lastBackfillSummary =>
      metadataRepo.lastBackfillSummary;

  @override
  List<ServiceLifeCircleBean> get initDependencies => [
    metadataRepo,
    metadataSetting,
    localMangaService,
    pathSetting,
  ];

  @override
  Future<void> doInit() async {}

  @override
  Future<void> doAfterReady() async {
    await backfillExisting();
  }

  Future<List<Manga>> attachAndRecognizeNew(
    List<Manga> mangas, {
    required Set<String> newIds,
  }) async {
    var autoRecognize = false;
    try {
      autoRecognize = metadataSetting.autoRecognizeNew.value;
    } catch (_) {}
    if (autoRecognize && newIds.isNotEmpty) {
      await recognizeIds(newIds.toList(), fillBlanksOnly: true);
    }
    return _attachOrThrow(mangas);
  }

  Future<({int filled, bool ok})> recognizeIds(
    List<String> ids, {
    required bool fillBlanksOnly,
    bool overwriteAutomatic = false,
  }) async {
    if (ids.isEmpty) return (filled: 0, ok: true);
    final rulesResult = await metadataRepo.listRules();
    final rules = rulesResult.okValue;
    if (rules == null) return (filled: 0, ok: false);
    final records = await MangaDao.getMangasByIds(ids);
    final results = await authorRecognitionService.matchAll([
      for (final r in records) r.title,
    ], rules);
    var filled = 0;
    var ok = true;
    for (var i = 0; i < records.length; i++) {
      final result = i < results.length
          ? results[i]
          : await authorRecognitionService.match(records[i].title, rules);
      if (result.error != null) {
        LogUtil.e('识别失败 ${records[i].title}: ${result.error}');
        ok = false;
        continue;
      }
      final applied = await metadataRepo.applyRecognition(
        mangaId: records[i].id,
        result: result,
        overwriteAutomatic: overwriteAutomatic,
        fillBlanksOnly: fillBlanksOnly,
      );
      if (applied is Err<bool>) {
        ok = false;
        continue;
      }
      if (applied.okValue == true) filled++;
    }
    return (filled: filled, ok: ok);
  }

  Future<void> backfillExisting() async {
    try {
      var alreadyDone = false;
      try {
        alreadyDone = metadataSetting.historicalBackfillCompleted;
      } catch (_) {}
      if (alreadyDone) return;
      final records = await MangaDao.getAllMangas();
      final pending = records
          .where(
            (r) => r.recognitionVersion < AuthorRuleDefaults.recognitionVersion,
          )
          .toList();
      var filled = 0;
      var ok = true;
      const batchSize = 40;
      for (var i = 0; i < pending.length; i += batchSize) {
        final batch = pending.skip(i).take(batchSize).toList();
        final result = await recognizeIds(
          batch.map((e) => e.id).toList(),
          fillBlanksOnly: true,
        );
        filled += result.filled;
        if (!result.ok) ok = false;
        await Future<void>.delayed(Duration.zero);
      }
      if (pending.isNotEmpty) await refreshLocalCaches();
      if (ok) {
        try {
          await metadataSetting.saveHistoricalBackfillCompleted(true);
        } catch (_) {}
      }
      if (filled > 0) {
        lastBackfillSummary.value = AppStrings.backfillSummary(filled);
      }
    } catch (e) {
      LogUtil.e('后台补全识别失败', error: e);
    }
  }

  Future<Result<RecognitionPreview>> previewReRecognize() =>
      metadataRepo.previewReRecognize();

  Future<Result<void>> applyReRecognize({required bool overwriteAutomatic}) =>
      metadataRepo.applyReRecognize(overwriteAutomatic: overwriteAutomatic);

  Future<Result<void>> restoreAutoAuthor(String mangaId) =>
      metadataRepo.restoreAutoRecognition(mangaId);

  Future<void> refreshLocalCaches() async {
    final result = await metadataRepo.refreshLocalCaches();
    if (result is Err<void>) {
      throw Exception(result.message);
    }
  }

  Future<List<Manga>> loadCategoryMangas({
    int? authorId,
    bool unidentifiedAuthor = false,
    int? tagId,
    bool untagged = false,
  }) async {
    final result = await metadataRepo.loadCategoryMangas(
      authorId: authorId,
      unidentifiedAuthor: unidentifiedAuthor,
      tagId: tagId,
      untagged: untagged,
    );
    if (result is Ok<List<Manga>>) return result.value;
    throw Exception(result.errMessage ?? AppStrings.loadCategoryWorksFailed);
  }

  Future<List<Manga>> _attachOrThrow(List<Manga> mangas) async {
    final attached = await metadataRepo.attachMetadata(mangas);
    if (attached is Ok<List<Manga>>) return attached.value;
    throw Exception(attached.errMessage ?? AppStrings.attachMetadataFailed);
  }
}
