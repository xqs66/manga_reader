import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:manga_reader/core/constants/author_rule_defaults.dart';
import 'package:manga_reader/database/table/author.dart';
import 'package:manga_reader/database/table/author_rule.dart';
import 'package:manga_reader/database/table/group.dart';
import 'package:manga_reader/database/table/manga_author.dart';
import 'package:manga_reader/database/table/manga_tag.dart';
import 'package:manga_reader/database/table/tag.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/constants/constants.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'table/manga.dart';

part 'database.g.dart';

AppDatabase appDb = AppDatabase();

@DriftDatabase(tables: [Manga, Group, Tags, MangaTags, Authors, MangaAuthors, AuthorRules])
class AppDatabase extends _$AppDatabase {
  AppDatabase._internal() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  static final AppDatabase _instance = AppDatabase._internal();

  factory AppDatabase() => _instance;

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await _insertDefaultGroup();
        await insertBuiltInAuthorRules();
      },
      onUpgrade: (Migrator m, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          await m.addColumn(group, group.parentPath);
        }
        if (oldVersion < 3) {
          await m.addColumn(manga, manga.coverPath);
        }
        if (oldVersion < 4) {
          await m.addColumn(manga, manga.parsedTitle);
          await m.addColumn(manga, manga.circle);
          await m.addColumn(manga, manga.authorSource);
          await m.addColumn(manga, manga.matchedRuleId);
          await m.addColumn(manga, manga.recognitionVersion);
          await m.createTable(tags);
          await m.createTable(mangaTags);
          await m.createTable(authors);
          await m.createTable(mangaAuthors);
          await m.createTable(authorRules);
          await insertBuiltInAuthorRules();
        }
      },
    );
  }

  Future<void> insertBuiltInAuthorRules() async {
    final existing = await select(authorRules).get();
    if (existing.any((r) => r.isBuiltIn)) return;
    await into(authorRules).insert(AuthorRulesCompanion.insert(
      id: const Value(AuthorRuleDefaults.circleAuthorId),
      name: AuthorRuleDefaults.circleAuthorName,
      pattern: AuthorRuleDefaults.circleAuthorPattern,
      priority: 1,
      isBuiltIn: const Value(true),
    ));
    await into(authorRules).insert(AuthorRulesCompanion.insert(
      id: const Value(AuthorRuleDefaults.authorId),
      name: AuthorRuleDefaults.authorName,
      pattern: AuthorRuleDefaults.authorPattern,
      priority: 2,
      isBuiltIn: const Value(true),
    ));
  }

  Future<void> _insertDefaultGroup() async {
    await into(
      group,
    ).insert(GroupCompanion.insert(groupName: AppStrings.defaultGroup, parentPath: const Value(''), sortOrder: 0));
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(dbFolder.path, 'sqlite.db'));
    return NativeDatabase(dbFile);
  });
}
