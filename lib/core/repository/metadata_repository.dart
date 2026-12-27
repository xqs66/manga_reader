import 'package:flutter/foundation.dart';
import 'package:manga_reader/models/author_rule.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_author.dart';
import 'package:manga_reader/models/manga_metadata.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/models/recognition_preview.dart';
import 'package:manga_reader/models/recognition_result.dart';
import 'package:manga_reader/models/result.dart';

class TagCount {
  final MangaTag tag;
  final int count;
  const TagCount({required this.tag, required this.count});
}

class AuthorCount {
  final MangaAuthor author;
  final int count;
  const AuthorCount({required this.author, required this.count});
}

abstract class MetadataRepository {
  ValueNotifier<String?> get lastBackfillSummary;

  Future<Result<Map<String, MangaMetadata>>> loadMetadata(List<String> mangaIds);

  Future<Result<List<Manga>>> attachMetadata(List<Manga> mangas);

  Future<Result<List<Manga>>> loadCategoryMangas({
    String? parentPath,
    int? authorId,
    bool unidentifiedAuthor = false,
    int? tagId,
    bool untagged = false,
  });

  Future<Result<void>> refreshLocalCaches();

  Future<Result<RecognitionPreview>> previewReRecognize();

  Future<Result<void>> applyReRecognize({required bool overwriteAutomatic});

  Future<Result<void>> restoreAutoRecognition(String mangaId);

  String? validateRulePattern(String pattern);

  Future<Result<RecognitionResult>> testRule({
    required String input,
    required List<AuthorRule> rules,
    int? onlyRuleId,
  });

  Future<Result<List<TagCount>>> listTags(
    List<String> parentPaths, {
    bool includeUnused = false,
  });

  Future<Result<int>> untaggedCount(List<String> parentPaths);

  Future<Result<MangaTag>> createTag(String name, int color);

  Future<Result<void>> updateTag(int id, {String? name, int? color});

  Future<Result<void>> deleteTag(int id);

  Future<Result<List<MangaTag>>> allTags();

  Future<Result<List<AuthorCount>>> listAuthors(List<String> parentPaths);

  Future<Result<int>> unidentifiedCount(List<String> parentPaths);

  Future<Result<List<MangaAuthor>>> allAuthors();

  Future<Result<void>> setManualAuthor(String mangaId, String? authorName);

  Future<Result<void>> restoreAutoAuthor(String mangaId, RecognitionResult result);

  Future<Result<void>> replaceMangaTags(String mangaId, List<int> tagIds);

  Future<Result<Map<int, int>>> tagSelectionCounts(
    List<String> mangaIds,
    List<int> tagIds,
  );

  Future<Result<void>> applyTagDiff({
    required List<String> mangaIds,
    required Map<int, bool> addOrRemove,
  });

  Future<Result<bool>> applyRecognition({
    required String mangaId,
    required RecognitionResult result,
    required bool overwriteAutomatic,
    required bool fillBlanksOnly,
  });

  Future<Result<void>> markRecognitionProcessed(String mangaId);

  Future<Result<void>> migrateMetadata(String fromId, String toId);

  Future<Result<void>> inheritMergedTags({
    required String targetId,
    required List<String> sourceIds,
  });

  Future<Result<void>> deleteMetadata(String mangaId);

  Future<Result<List<AuthorRule>>> listRules();

  Future<Result<AuthorRule>> createRule(String name, String pattern);

  Future<Result<void>> updateRule(
    int id, {
    String? name,
    String? pattern,
    bool? enabled,
  });

  Future<Result<void>> deleteRule(int id);

  Future<Result<void>> reorderRules(List<int> orderedIds);

  Future<Result<void>> restoreBuiltInRule(int id);

  Future<Result<List<String>>> mangaIdsForCategory({
    required List<String> parentPaths,
    int? authorId,
    bool unidentifiedAuthor = false,
    int? tagId,
    bool untagged = false,
  });
}
