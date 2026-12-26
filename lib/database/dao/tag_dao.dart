import 'package:drift/drift.dart';
import 'package:manga_reader/core/utils/metadata_names.dart';
import 'package:manga_reader/database/database.dart';

class TagDao {
  static Future<List<TagRow>> getAll() {
    return (appDb.select(appDb.tags)..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  static Future<TagRow?> getById(int id) {
    return (appDb.select(appDb.tags)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  static Future<TagRow?> findByName(String name) async {
    final key = MetadataNames.key(name);
    if (key.isEmpty) return null;
    final rows = await appDb.select(appDb.tags).get();
    for (final row in rows) {
      if (MetadataNames.key(row.name) == key) return row;
    }
    return null;
  }

  static Future<TagRow> getOrCreate(String name, int color) async {
    final existing = await findByName(name);
    if (existing != null) return existing;
    final id = await appDb.into(appDb.tags).insert(
          TagsCompanion.insert(
            name: MetadataNames.normalize(name),
            color: color,
          ),
        );
    return (await getById(id))!;
  }

  static Future<void> updateTag(int id, {String? name, int? color}) {
    return (appDb.update(appDb.tags)..where((t) => t.id.equals(id))).write(
      TagsCompanion(
        name: name == null ? const Value.absent() : Value(MetadataNames.normalize(name)),
        color: color == null ? const Value.absent() : Value(color),
      ),
    );
  }

  static Future<void> deleteTag(int id) {
    return appDb.transaction(() async {
      await (appDb.delete(appDb.mangaTags)..where((t) => t.tagId.equals(id))).go();
      await (appDb.delete(appDb.tags)..where((t) => t.id.equals(id))).go();
    });
  }

  static Future<List<MangaTagLink>> getLinksForMangaIds(List<String> mangaIds) {
    if (mangaIds.isEmpty) return Future.value([]);
    return (appDb.select(appDb.mangaTags)..where((t) => t.mangaId.isIn(mangaIds)))
        .get();
  }

  static Future<List<MangaTagLink>> getLinksForTag(int tagId) {
    return (appDb.select(appDb.mangaTags)..where((t) => t.tagId.equals(tagId)))
        .get();
  }

  static Future<List<MangaTagLink>> getAllLinks() {
    return appDb.select(appDb.mangaTags).get();
  }

  static Future<void> replaceMangaTags(String mangaId, List<int> tagIds) {
    return appDb.transaction(() async {
      await (appDb.delete(appDb.mangaTags)..where((t) => t.mangaId.equals(mangaId)))
          .go();
      await appDb.batch((batch) {
        for (final tagId in tagIds.toSet()) {
          batch.insert(
            appDb.mangaTags,
            MangaTagsCompanion.insert(mangaId: mangaId, tagId: tagId),
          );
        }
      });
    });
  }

  static Future<void> addTagsToMangas(List<String> mangaIds, int tagId) {
    if (mangaIds.isEmpty) return Future.value();
    return appDb.batch((batch) {
      for (final mangaId in mangaIds) {
        batch.insert(
          appDb.mangaTags,
          MangaTagsCompanion.insert(mangaId: mangaId, tagId: tagId),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  static Future<void> removeTagFromMangas(List<String> mangaIds, int tagId) {
    if (mangaIds.isEmpty) return Future.value();
    return (appDb.delete(appDb.mangaTags)
          ..where((t) => t.tagId.equals(tagId) & t.mangaId.isIn(mangaIds)))
        .go();
  }

  static Future<void> deleteLinksForManga(String mangaId) {
    return (appDb.delete(appDb.mangaTags)..where((t) => t.mangaId.equals(mangaId)))
        .go();
  }

  static Future<void> copyLinks(String fromMangaId, String toMangaId) async {
    final links = await (appDb.select(appDb.mangaTags)
          ..where((t) => t.mangaId.equals(fromMangaId)))
        .get();
    await appDb.batch((batch) {
      for (final link in links) {
        batch.insert(
          appDb.mangaTags,
          MangaTagsCompanion.insert(mangaId: toMangaId, tagId: link.tagId),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }
}
