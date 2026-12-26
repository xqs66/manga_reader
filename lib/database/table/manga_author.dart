import 'package:drift/drift.dart';

@DataClassName('MangaAuthorLink')
@TableIndex(name: 'manga_authors_author_id', columns: {#authorId})
class MangaAuthors extends Table {
  @override
  String get tableName => 'manga_authors';

  TextColumn get mangaId => text()();

  IntColumn get authorId => integer()();

  @override
  Set<Column<Object>> get primaryKey => {mangaId, authorId};
}
