import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Value;
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/constants/author_rule_defaults.dart';
import 'package:manga_reader/core/enums/author_source.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';
import 'package:manga_reader/core/utils/log_util.dart';
import 'package:manga_reader/core/utils/metadata_names.dart';
import 'package:manga_reader/database/dao/author_dao.dart';
import 'package:manga_reader/database/dao/author_rule_dao.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/database/dao/tag_dao.dart';
import 'package:manga_reader/database/database.dart';
import 'package:manga_reader/models/author_rule.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_author.dart';
import 'package:manga_reader/models/manga_metadata.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/models/recognition_result.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/service/author_recognition_service.dart';
import 'package:manga_reader/service/base/service_lifecircle_bean.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:manga_reader/service/metadata_sync_service.dart';
import 'package:manga_reader/settings/path_setting.dart';

MetadataRepositoryImpl metadataRepo = MetadataRepositoryImpl();

const defaultTagColor = 0xFF1D9BF0;

class MetadataRepositoryImpl
    with ServiceBeanMixin
    implements MetadataRepository, ServiceLifeCircleBean {
  @override
  final lastBackfillSummary = ValueNotifier<String?>(null);

  @override
  List<ServiceLifeCircleBean> get initDependencies => [];

  @override
  Future<void> doInit() async {
    Get.put<MetadataRepository>(this);
    await _upgradeBuiltInCircleRule();
  }

  static const _legacyCircleAuthorPattern =
      r'^[\[【]\s*(?<circle>.+?)\s*[\(（]\s*(?<author>[^\)）]+?)\s*[\)）]\s*[\]】]\s*(?<title>.*)$';

  Future<void> _upgradeBuiltInCircleRule() async {
    final rules = await AuthorRuleDao.getAll();
    for (final rule in rules) {
      if (rule.isBuiltIn &&
          rule.id == AuthorRuleDefaults.circleAuthorId &&
          rule.pattern == _legacyCircleAuthorPattern) {
        await AuthorRuleDao.updateRule(
          rule.id,
          pattern: AuthorRuleDefaults.circleAuthorPattern,
        );
      }
    }
  }

  @override
  Future<void> doAfterReady() async {}

  Future<Result<T>> _guard<T>(Future<T> Function() fn, String errorMsg) async {
    try {
      return Ok(await fn());
    } catch (e) {
      LogUtil.e(errorMsg, error: e);
      return Err(errorMsg, e);
    }
  }

  MangaTag _toTag(TagRow row) =>
      MangaTag(id: row.id, name: row.name, color: row.color);

  MangaAuthor _toAuthor(AuthorRow row) =>
      MangaAuthor(id: row.id, name: row.name);

  AuthorRule _toRule(AuthorRuleRow row) => AuthorRule(
    id: row.id,
    name: row.name,
    pattern: row.pattern,
    priority: row.priority,
    enabled: row.enabled,
    isBuiltIn: row.isBuiltIn,
  );

  AuthorSource _sourceOf(int value) {
    if (value < 0 || value >= AuthorSource.values.length) {
      return AuthorSource.unrecognized;
    }
    return AuthorSource.values[value];
  }

  @override
  Future<Result<Map<String, MangaMetadata>>> loadMetadata(
    List<String> mangaIds,
  ) => _guard(() => _loadMetadata(mangaIds), AppStrings.loadMetadataFailed);

  Future<Map<String, MangaMetadata>> _loadMetadata(
    List<String> mangaIds,
  ) async {
    if (mangaIds.isEmpty) return {};
    final records = await MangaDao.getMangasByIds(mangaIds);
    final tagLinks = await TagDao.getLinksForMangaIds(mangaIds);
    final authorLinks = await AuthorDao.getLinksForMangaIds(mangaIds);
    final tags = {for (final t in await TagDao.getAll()) t.id: t};
    final authors = {for (final a in await AuthorDao.getAll()) a.id: a};
    final rules = {for (final r in await AuthorRuleDao.getAll()) r.id: r};

    final tagsByManga = <String, List<MangaTag>>{};
    for (final link in tagLinks) {
      final tag = tags[link.tagId];
      if (tag == null) continue;
      (tagsByManga[link.mangaId] ??= []).add(_toTag(tag));
    }
    final authorByManga = <String, MangaAuthor>{};
    for (final link in authorLinks) {
      final author = authors[link.authorId];
      if (author == null) continue;
      authorByManga[link.mangaId] = _toAuthor(author);
    }

    final result = <String, MangaMetadata>{};
    for (final record in records) {
      final rule = record.matchedRuleId == null
          ? null
          : rules[record.matchedRuleId!];
      result[record.id] = MangaMetadata(
        author: authorByManga[record.id],
        tags: tagsByManga[record.id] ?? const [],
        circle: record.circle,
        parsedTitle: record.parsedTitle,
        authorSource: _sourceOf(record.authorSource),
        matchedRuleId: record.matchedRuleId,
        matchedRuleName: rule?.name,
        recognitionVersion: record.recognitionVersion,
      );
    }
    return result;
  }

  @override
  Future<Result<List<Manga>>> attachMetadata(List<Manga> mangas) =>
      _guard(() async {
        if (mangas.isEmpty) return mangas;
        final meta = await _loadMetadata(mangas.map((m) => m.id.value).toList());
        return [
          for (final manga in mangas)
            manga.copyWith(
              metadata: meta[manga.id.value] ?? const MangaMetadata(),
            ),
        ];
      }, AppStrings.attachMetadataFailed);

  Future<Set<String>> _idsInPaths(List<String> parentPaths) async {
    final records = await MangaDao.getMangasByParentPaths(parentPaths);
    return records.map((r) => r.id).toSet();
  }

  @override
  Future<Result<List<TagCount>>> listTags(
    List<String> parentPaths, {
    bool includeUnused = false,
  }) => _guard(() async {
    final ids = await _idsInPaths(parentPaths);
    final links = await TagDao.getAllLinks();
    final counts = <int, int>{};
    for (final link in links) {
      if (!ids.contains(link.mangaId)) continue;
      counts[link.tagId] = (counts[link.tagId] ?? 0) + 1;
    }
    final tags = await TagDao.getAll();
    return [
      for (final tag in tags)
        if (includeUnused || (counts[tag.id] ?? 0) > 0)
          TagCount(tag: _toTag(tag), count: counts[tag.id] ?? 0),
    ];
  }, AppStrings.loadTagsFailed);

  @override
  Future<Result<int>> untaggedCount(List<String> parentPaths) =>
      _guard(() async {
        final ids = await _idsInPaths(parentPaths);
        final tagged = (await TagDao.getAllLinks())
            .map((e) => e.mangaId)
            .where(ids.contains)
            .toSet();
        return ids.length - tagged.length;
      }, AppStrings.loadUntaggedCountFailed);

  @override
  Future<Result<MangaTag>> createTag(String name, int color) =>
      _guard(() async {
        final normalized = MetadataNames.normalize(name);
        if (normalized.isEmpty) throw Exception(AppStrings.emptyTagName);
        final existing = await TagDao.findByName(normalized);
        if (existing != null) return _toTag(existing);
        return _toTag(await TagDao.getOrCreate(normalized, color));
      }, AppStrings.createTagFailed);

  @override
  Future<Result<void>> updateTag(int id, {String? name, int? color}) =>
      _guard(() async {
        if (name != null) {
          final normalized = MetadataNames.normalize(name);
          if (normalized.isEmpty) throw Exception(AppStrings.emptyTagName);
          final existing = await TagDao.findByName(normalized);
          if (existing != null && existing.id != id) {
            throw Exception(AppStrings.tagNameExists);
          }
          await TagDao.updateTag(id, name: normalized, color: color);
        } else {
          await TagDao.updateTag(id, color: color);
        }
      }, AppStrings.updateTagFailed);

  @override
  Future<Result<void>> deleteTag(int id) =>
      _guard(() => TagDao.deleteTag(id), AppStrings.deleteTagFailed);

  @override
  Future<Result<List<MangaTag>>> allTags() => _guard(
    () async => (await TagDao.getAll()).map(_toTag).toList(),
    AppStrings.loadTagsFailed,
  );

  @override
  Future<Result<List<AuthorCount>>> listAuthors(List<String> parentPaths) =>
      _guard(() async {
        final ids = await _idsInPaths(parentPaths);
        final links = await AuthorDao.getAllLinks();
        final counts = <int, int>{};
        for (final link in links) {
          if (!ids.contains(link.mangaId)) continue;
          counts[link.authorId] = (counts[link.authorId] ?? 0) + 1;
        }
        final authors = await AuthorDao.getAll();
        return [
          for (final author in authors)
            if ((counts[author.id] ?? 0) > 0)
              AuthorCount(author: _toAuthor(author), count: counts[author.id]!),
        ];
      }, AppStrings.loadAuthorsFailed);

  @override
  Future<Result<int>> unidentifiedCount(List<String> parentPaths) =>
      _guard(() async {
        final ids = await _idsInPaths(parentPaths);
        final identified = (await AuthorDao.getAllLinks())
            .map((e) => e.mangaId)
            .where(ids.contains)
            .toSet();
        return ids.length - identified.length;
      }, AppStrings.loadUnidentifiedCountFailed);

  @override
  Future<Result<List<MangaAuthor>>> allAuthors() => _guard(
    () async => (await AuthorDao.getAll()).map(_toAuthor).toList(),
    AppStrings.loadAuthorsFailed,
  );

  @override
  Future<Result<void>> setManualAuthor(String mangaId, String? authorName) =>
      _guard(() async {
        await appDb.transaction(() async {
          final name = authorName == null
              ? ''
              : MetadataNames.normalize(authorName);
          int? authorId;
          if (name.isNotEmpty) {
            authorId = (await AuthorDao.getOrCreate(name)).id;
          }
          await AuthorDao.setMangaAuthor(mangaId, authorId);
          await MangaDao.updateManga(
            MangaCompanion(
              id: Value(mangaId),
              authorSource: Value(AuthorSource.manual.index),
            ),
          );
        });
      }, AppStrings.saveAuthorFailed);

  @override
  Future<Result<void>> restoreAutoAuthor(
    String mangaId,
    RecognitionResult result,
  ) => _guard(() async {
    await _applyRecognition(
      mangaId: mangaId,
      result: result,
      overwriteAutomatic: true,
      fillBlanksOnly: false,
      restoreManual: true,
    );
  }, AppStrings.restoreAutoRecognitionFailed);

  @override
  Future<Result<void>> replaceMangaTags(String mangaId, List<int> tagIds) =>
      _guard(() => TagDao.replaceMangaTags(mangaId, tagIds), AppStrings.saveTagsFailed);

  @override
  Future<Result<Map<int, int>>> tagSelectionCounts(
    List<String> mangaIds,
    List<int> tagIds,
  ) => _guard(() async {
    final links = await TagDao.getLinksForMangaIds(mangaIds);
    final counts = {for (final id in tagIds) id: 0};
    for (final link in links) {
      if (counts.containsKey(link.tagId)) {
        counts[link.tagId] = counts[link.tagId]! + 1;
      }
    }
    return counts;
  }, AppStrings.loadTagSelectionFailed);

  @override
  Future<Result<void>> applyTagDiff({
    required List<String> mangaIds,
    required Map<int, bool> addOrRemove,
  }) => _guard(() async {
    await appDb.transaction(() async {
      for (final entry in addOrRemove.entries) {
        if (entry.value) {
          await TagDao.addTagsToMangas(mangaIds, entry.key);
        } else {
          await TagDao.removeTagFromMangas(mangaIds, entry.key);
        }
      }
    });
  }, AppStrings.applyTagDiffFailed);

  @override
  Future<Result<bool>> applyRecognition({
    required String mangaId,
    required RecognitionResult result,
    required bool overwriteAutomatic,
    required bool fillBlanksOnly,
  }) => _guard(
    () => _applyRecognition(
      mangaId: mangaId,
      result: result,
      overwriteAutomatic: overwriteAutomatic,
      fillBlanksOnly: fillBlanksOnly,
    ),
    AppStrings.saveRecognitionFailed,
  );

  Future<void> recognizeRenamedManga(String id, String title) async {
    final rules = (await listRules()).okValue;
    if (rules == null) throw StateError(AppStrings.saveRecognitionFailed);
    final result = await authorRecognitionService.match(title, rules);
    await _applyRecognition(
      mangaId: id,
      result: result,
      overwriteAutomatic: true,
      fillBlanksOnly: false,
      refreshManualTitle: true,
    );
  }

  Future<bool> _applyRecognition({
    required String mangaId,
    required RecognitionResult result,
    required bool overwriteAutomatic,
    required bool fillBlanksOnly,
    bool restoreManual = false,
    bool refreshManualTitle = false,
  }) async {
    if (result.error != null) throw StateError(result.error!);
    var wroteAuthor = false;
    await appDb.transaction(() async {
      final record = await MangaDao.getManga(mangaId);
      if (record == null) throw StateError(AppStrings.mangaMissingRecord);
      final source = _sourceOf(record.authorSource);
      if (source == AuthorSource.manual && !restoreManual) {
        if (refreshManualTitle) {
          await MangaDao.updateManga(MangaCompanion(
            id: Value(mangaId),
            parsedTitle: Value(result.matched ? _cleanTitle(result.title) : null),
            circle: Value(result.matched ? _cleanTitle(result.circle) : null),
            matchedRuleId: Value(result.ruleId),
          ));
        }
        return;
      }

      final existingAuthor = await AuthorDao.getLinksForMangaIds([mangaId]);
      final hasAuthor = existingAuthor.isNotEmpty;
      final canReplaceAuthor =
          result.matched &&
          (!hasAuthor || (!fillBlanksOnly && overwriteAutomatic));

      if (canReplaceAuthor) {
        final author = await AuthorDao.getOrCreate(result.author!);
        await AuthorDao.setMangaAuthor(mangaId, author.id);
        await MangaDao.updateManga(
          MangaCompanion(
            id: Value(mangaId),
            parsedTitle: Value(_cleanTitle(result.title)),
            circle: Value(_cleanTitle(result.circle)),
            authorSource: Value(AuthorSource.automatic.index),
            matchedRuleId: Value(result.ruleId),
            recognitionVersion: const Value(
              AuthorRuleDefaults.recognitionVersion,
            ),
          ),
        );
        wroteAuthor = true;
        return;
      }

      if (!result.matched &&
          !fillBlanksOnly &&
          overwriteAutomatic &&
          (restoreManual ||
              hasAuthor ||
              record.parsedTitle != null ||
              record.circle != null ||
              record.matchedRuleId != null)) {
        await AuthorDao.setMangaAuthor(mangaId, null);
        await MangaDao.updateManga(
          MangaCompanion(
            id: Value(mangaId),
            parsedTitle: const Value(null),
            circle: const Value(null),
            authorSource: Value(AuthorSource.unrecognized.index),
            matchedRuleId: const Value(null),
            recognitionVersion: const Value(
              AuthorRuleDefaults.recognitionVersion,
            ),
          ),
        );
        return;
      }

      await MangaDao.updateManga(
        MangaCompanion(
          id: Value(mangaId),
          parsedTitle:
              !result.matched || hasAuthor || record.parsedTitle != null
              ? const Value.absent()
              : Value(_cleanTitle(result.title)),
          circle: !result.matched || hasAuthor || record.circle != null
              ? const Value.absent()
              : Value(_cleanTitle(result.circle)),
          recognitionVersion: const Value(
            AuthorRuleDefaults.recognitionVersion,
          ),
        ),
      );
    });
    return wroteAuthor;
  }

  String? _cleanTitle(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<Result<void>> markRecognitionProcessed(String mangaId) =>
      _guard(() async {
        await MangaDao.updateManga(
          MangaCompanion(
            id: Value(mangaId),
            recognitionVersion: const Value(
              AuthorRuleDefaults.recognitionVersion,
            ),
          ),
        );
      }, AppStrings.updateRecognitionVersionFailed);

  @override
  Future<Result<void>> migrateMetadata(String fromId, String toId) =>
      _guard(() async {
        await appDb.transaction(() async {
          final from = await MangaDao.getManga(fromId);
          if (from == null) return;
          await MangaDao.updateManga(
            MangaCompanion(
              id: Value(toId),
              parsedTitle: Value(from.parsedTitle),
              circle: Value(from.circle),
              authorSource: Value(from.authorSource),
              matchedRuleId: Value(from.matchedRuleId),
              recognitionVersion: Value(from.recognitionVersion),
            ),
          );
          await TagDao.copyLinks(fromId, toId);
          await AuthorDao.copyLinks(fromId, toId);
        });
      }, AppStrings.migrateMetadataFailed);

  @override
  Future<Result<void>> inheritMergedTags({
    required String targetId,
    required List<String> sourceIds,
  }) => _guard(() async {
    final tagIds = <int>{};
    for (final id in sourceIds) {
      final links = await TagDao.getLinksForMangaIds([id]);
      tagIds.addAll(links.map((e) => e.tagId));
    }
    await TagDao.replaceMangaTags(targetId, tagIds.toList());
  }, AppStrings.inheritMergedTagsFailed);

  @override
  Future<Result<void>> deleteMetadata(String mangaId) => _guard(() async {
    await appDb.transaction(() async {
      await TagDao.deleteLinksForManga(mangaId);
      await AuthorDao.deleteLinksForManga(mangaId);
    });
  }, AppStrings.deleteMetadataFailed);

  @override
  Future<Result<List<AuthorRule>>> listRules() => _guard(
    () async => (await AuthorRuleDao.getAll()).map(_toRule).toList(),
    AppStrings.loadRulesFailed,
  );

  @override
  Future<Result<AuthorRule>> createRule(String name, String pattern) =>
      _guard(() async {
        final id = await AuthorRuleDao.insert(
          name: name.trim(),
          pattern: pattern,
          priority: await AuthorRuleDao.nextPriority(),
        );
        return _toRule((await AuthorRuleDao.getById(id))!);
      }, AppStrings.createRuleFailed);

  @override
  Future<Result<void>> updateRule(
    int id, {
    String? name,
    String? pattern,
    bool? enabled,
  }) => _guard(
    () => AuthorRuleDao.updateRule(
      id,
      name: name,
      pattern: pattern,
      enabled: enabled,
    ),
    AppStrings.updateRuleFailed,
  );

  @override
  Future<Result<void>> deleteRule(int id) => _guard(() async {
    final row = await AuthorRuleDao.getById(id);
    if (row == null) return;
    if (row.isBuiltIn) throw Exception(AppStrings.builtInRuleReadonly);
    await AuthorRuleDao.deleteRule(id);
  }, AppStrings.deleteRuleFailed);

  @override
  Future<Result<void>> reorderRules(List<int> orderedIds) =>
      _guard(() => AuthorRuleDao.reorder(orderedIds), AppStrings.reorderRulesFailed);

  @override
  Future<Result<void>> restoreBuiltInRule(int id) =>
      _guard(() => AuthorRuleDao.restoreBuiltIn(id), AppStrings.restoreBuiltInRuleFailed);

  @override
  Future<Result<List<String>>> mangaIdsForCategory({
    required List<String> parentPaths,
    int? authorId,
    bool unidentifiedAuthor = false,
    int? tagId,
    bool untagged = false,
  }) => _guard(() async {
    final ids = await _idsInPaths(parentPaths);
    if (unidentifiedAuthor) {
      final identified = (await AuthorDao.getAllLinks())
          .map((e) => e.mangaId)
          .toSet();
      return ids.where((id) => !identified.contains(id)).toList();
    }
    if (authorId != null) {
      final linked = (await AuthorDao.getLinksForAuthor(
        authorId,
      )).map((e) => e.mangaId).toSet();
      return ids.where(linked.contains).toList();
    }
    if (untagged) {
      final tagged = (await TagDao.getAllLinks()).map((e) => e.mangaId).toSet();
      return ids.where((id) => !tagged.contains(id)).toList();
    }
    if (tagId != null) {
      final linked = (await TagDao.getLinksForTag(
        tagId,
      )).map((e) => e.mangaId).toSet();
      return ids.where(linked.contains).toList();
    }
    return ids.toList();
  }, AppStrings.loadCategoryWorksFailed);

  Future<Result<T>> _guardRecognition<T>(
    Future<Result<T>> Function() run,
  ) async {
    try {
      return await run();
    } catch (e) {
      LogUtil.e(AppStrings.recognitionFailed, error: e);
      return Err(AppStrings.recognitionFailed, e);
    }
  }

  Future<List<Manga>> _attachOrThrow(List<Manga> mangas) async {
    final attached = await attachMetadata(mangas);
    final value = attached.okValue;
    if (value == null) throw Exception(attached.errMessage);
    return value;
  }

  Future<void> _refreshOrThrow() async {
    final refreshed = await refreshLocalCaches();
    if (refreshed is Err<void>) throw Exception(refreshed.message);
  }

  @override
  Future<Result<void>> refreshLocalCaches() => _guard(() async {
    for (final path in localMangaService.settingPath2Mangas.keys.toList()) {
      final list = localMangaService.settingPath2Mangas[path];
      if (list == null) continue;
      localMangaService.settingPath2Mangas[path] = await _attachOrThrow(list);
    }
  }, AppStrings.attachMetadataFailed);

  @override
  Future<Result<List<Manga>>> loadCategoryMangas({
    String? parentPath,
    int? authorId,
    bool unidentifiedAuthor = false,
    int? tagId,
    bool untagged = false,
  }) => _guard(() async {
    final paths = parentPath == null ? pathSetting.paths.toList() : [parentPath];
    final idsResult = await mangaIdsForCategory(
      parentPaths: paths,
      authorId: authorId,
      unidentifiedAuthor: unidentifiedAuthor,
      tagId: tagId,
      untagged: untagged,
    );
    if (idsResult is! Ok<List<String>>) return <Manga>[];
    final wanted = idsResult.value.toSet();
    final mangas = <Manga>[];
    for (final path in paths) {
      final list =
          localMangaService.settingPath2Mangas[path] ??
          await localMangaService.loadMangasInDir(Directory(path));
      mangas.addAll(list.where((m) => wanted.contains(m.id.value)));
    }
    return _attachOrThrow(mangas);
  }, AppStrings.loadCategoryWorksFailed);

  @override
  Future<Result<RecognitionPreview>> previewReRecognize() =>
      _guardRecognition(() async {
        final records = await MangaDao.getAllMangas();
        final meta = await loadMetadata(records.map((e) => e.id).toList());
        final metadataById = meta.okValue;
        if (metadataById == null) return Err(meta.errMessage!);
        final rulesResult = await listRules();
        final rules = rulesResult.okValue;
        if (rules == null) return Err(rulesResult.errMessage!);
        final results = await authorRecognitionService.matchAll([
          for (final r in records) r.title,
        ], rules);
        var fillable = 0;
        var changed = 0;
        var locked = 0;
        var unmatched = 0;
        var cleared = 0;
        for (var i = 0; i < records.length; i++) {
          final metadata = metadataById[records[i].id];
          if (metadata?.authorSource == AuthorSource.manual) {
            locked++;
            continue;
          }
          final result = i < results.length ? results[i] : null;
          if (result == null || result.error != null) {
            return Err(result?.error ?? AppStrings.recognitionFailed);
          }
          if (!result.matched) {
            unmatched++;
            final current = metadata?.author?.name;
            if (current != null && current.isNotEmpty) cleared++;
            continue;
          }
          final current = metadata?.author?.name;
          if (current == null || current.isEmpty) {
            fillable++;
          } else if (current.toLowerCase() != result.author!.toLowerCase()) {
            changed++;
          }
        }
        return Ok(
          RecognitionPreview(
            scanned: records.length,
            fillable: fillable,
            changed: changed,
            locked: locked,
            unmatched: unmatched,
            cleared: cleared,
          ),
        );
      });

  @override
  Future<Result<void>> applyReRecognize({required bool overwriteAutomatic}) =>
      _guardRecognition(() async {
        final records = await MangaDao.getAllMangas();
        final result = await metadataSyncService.recognizeIds(
          records.map((e) => e.id).toList(),
          fillBlanksOnly: !overwriteAutomatic,
          overwriteAutomatic: overwriteAutomatic,
        );
        await _refreshOrThrow();
        if (!result.ok) return const Err(AppStrings.recognitionIncomplete);
        return const Ok(null);
      });

  @override
  Future<Result<void>> restoreAutoRecognition(String mangaId) =>
      _guardRecognition(() async {
        final record = await MangaDao.getManga(mangaId);
        if (record == null) return const Err(AppStrings.recognitionFailed);
        final rulesResult = await listRules();
        final rules = rulesResult.okValue;
        if (rules == null) return Err(rulesResult.errMessage!);
        final match = await authorRecognitionService.match(record.title, rules);
        if (match.error != null) return Err(match.error!);
        final saved = await restoreAutoAuthor(mangaId, match);
        if (saved.isOk) await _refreshOrThrow();
        return saved;
      });

  @override
  String? validateRulePattern(String pattern) =>
      authorRecognitionService.validatePattern(pattern);

  @override
  Future<Result<RecognitionResult>> testRule({
    required String input,
    required List<AuthorRule> rules,
    int? onlyRuleId,
  }) => _guard(
    () => authorRecognitionService.match(input, rules, onlyRuleId: onlyRuleId),
    AppStrings.recognitionFailed,
  );
}
