import 'package:drift/drift.dart';

@DataClassName('MangaTagLink')
@TableIndex(name: 'manga_tags_tag_id', columns: {#tagId})
class MangaTags extends Table {
  @override
  String get tableName => 'manga_tags';

  TextColumn get mangaId => text()();

  IntColumn get tagId => integer()();

  @override
  Set<Column<Object>> get primaryKey => {mangaId, tagId};
}
