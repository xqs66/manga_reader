import 'package:drift/drift.dart';
import 'package:manga_reader/core/utils/metadata_names.dart';
import 'package:manga_reader/database/database.dart';

class AuthorDao {
  static Future<List<AuthorRow>> getAll() {
    return (appDb.select(appDb.authors)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  static Future<AuthorRow?> getById(int id) {
    return (appDb.select(appDb.authors)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  static Future<AuthorRow?> findByName(String name) async {
    final key = MetadataNames.key(name);
    if (key.isEmpty) return null;
    final rows = await appDb.select(appDb.authors).get();
    for (final row in rows) {
      if (MetadataNames.key(row.name) == key) return row;
    }
    return null;
  }

  static Future<AuthorRow> getOrCreate(String name) async {
    final existing = await findByName(name);
    if (existing != null) return existing;
    final id = await appDb.into(appDb.authors).insert(
          AuthorsCompanion.insert(name: MetadataNames.normalize(name)),
        );
    return (await getById(id))!;
  }

  static Future<List<MangaAuthorLink>> getLinksForMangaIds(
    List<String> mangaIds,
  ) {
    if (mangaIds.isEmpty) return Future.value([]);
    return (appDb.select(appDb.mangaAuthors)
          ..where((t) => t.mangaId.isIn(mangaIds)))
        .get();
  }

  static Future<List<MangaAuthorLink>> getLinksForAuthor(int authorId) {
    return (appDb.select(appDb.mangaAuthors)
          ..where((t) => t.authorId.equals(authorId)))
        .get();
  }

  static Future<List<MangaAuthorLink>> getAllLinks() {
    return appDb.select(appDb.mangaAuthors).get();
  }

  static Future<void> setMangaAuthor(String mangaId, int? authorId) {
    return appDb.transaction(() async {
      await (appDb.delete(appDb.mangaAuthors)
            ..where((t) => t.mangaId.equals(mangaId)))
          .go();
      if (authorId != null) {
        await appDb.into(appDb.mangaAuthors).insert(
              MangaAuthorsCompanion.insert(mangaId: mangaId, authorId: authorId),
            );
      }
    });
  }

  static Future<void> deleteLinksForManga(String mangaId) {
    return (appDb.delete(appDb.mangaAuthors)
          ..where((t) => t.mangaId.equals(mangaId)))
        .go();
  }

  static Future<void> copyLinks(String fromMangaId, String toMangaId) async {
    final links = await (appDb.select(appDb.mangaAuthors)
          ..where((t) => t.mangaId.equals(fromMangaId)))
        .get();
    await appDb.batch((batch) {
      for (final link in links) {
        batch.insert(
          appDb.mangaAuthors,
          MangaAuthorsCompanion.insert(
            mangaId: toMangaId,
            authorId: link.authorId,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  static Future<void> deleteUnused() async {
    final used = (await getAllLinks()).map((e) => e.authorId).toSet();
    final authors = await getAll();
    await appDb.batch((batch) {
      for (final author in authors) {
        if (!used.contains(author.id)) {
          batch.delete(appDb.authors, author);
        }
      }
    });
  }
}
