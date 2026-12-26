import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/database/database.dart';

void main() {
  test('fresh database creates metadata tables and built-in rules', () async {
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(appDb.close);

    final rules = await appDb.select(appDb.authorRules).get();
    expect(rules.where((r) => r.isBuiltIn).length, 2);
    expect(await appDb.select(appDb.tags).get(), isEmpty);
    expect(await appDb.select(appDb.authors).get(), isEmpty);
  });

  test('v3 database upgrades without losing manga progress or groups', () async {
    appDb = AppDatabase.forTesting(NativeDatabase.memory(setup: (sqlite) {
      sqlite.execute('''
        CREATE TABLE manga (
          id TEXT NOT NULL PRIMARY KEY,
          parent_path TEXT NOT NULL,
          title TEXT NOT NULL,
          cover_path TEXT NOT NULL DEFAULT '',
          group_name TEXT NOT NULL DEFAULT '默认分组',
          tags TEXT NULL,
          last_read_time INTEGER NULL,
          last_read_page INTEGER NOT NULL DEFAULT 0,
          sort_order INTEGER NOT NULL,
          type INTEGER NOT NULL,
          size INTEGER NOT NULL,
          page_count INTEGER NOT NULL
        );
      ''');
      sqlite.execute('''
        CREATE TABLE IF NOT EXISTS "group" (
          group_name TEXT NOT NULL,
          is_expanded INTEGER NOT NULL DEFAULT 1 CHECK (is_expanded IN (0, 1)),
          parent_path TEXT NOT NULL DEFAULT '',
          sort_order INTEGER NOT NULL,
          PRIMARY KEY (group_name, parent_path)
        );
      ''');
      sqlite.execute(
        "INSERT INTO manga (id, parent_path, title, group_name, last_read_page, sort_order, type, size, page_count) "
        "VALUES ('m1', '/books', '[林夏] 海风邮局', '收藏', 12, 0, 1, 10, 20);",
      );
      sqlite.execute(
        "INSERT INTO \"group\" (group_name, is_expanded, parent_path, sort_order) VALUES ('收藏', 1, '/books', 0);",
      );
      sqlite.execute('PRAGMA user_version = 3;');
    }));
    addTearDown(appDb.close);

    final manga = await MangaDao.getManga('m1');
    expect(manga != null, isTrue);
    expect(manga!.title, '[林夏] 海风邮局');
    expect(manga.groupName, '收藏');
    expect(manga.lastReadPage, 12);
    expect(manga.recognitionVersion, 0);
    expect(manga.authorSource, 0);

    final groups = await appDb.select(appDb.group).get();
    expect(groups.any((g) => g.groupName == '收藏'), isTrue);

    final rules = await appDb.select(appDb.authorRules).get();
    expect(rules.where((r) => r.isBuiltIn).length, 2);
  });
}
