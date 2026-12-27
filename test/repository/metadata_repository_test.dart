import 'package:drift/native.dart';
import 'package:manga_reader/core/constants/author_rule_defaults.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/core/enums/author_source.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/database/database.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart' as model;
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/models/recognition_result.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:manga_reader/models/result.dart';

void main() {
  late MetadataRepositoryImpl repo;

  setUp(() async {
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    repo = MetadataRepositoryImpl();
    await MangaDao.insertManga(
      MangaCompanion.insert(
        id: 'm1',
        parentPath: '/books',
        title: '[林夏] 海风邮局',
        sortOrder: 0,
        type: 1,
        size: 1,
        pageCount: 10,
      ),
    );
    await MangaDao.insertManga(
      MangaCompanion.insert(
        id: 'm2',
        parentPath: '/books',
        title: '第二本',
        sortOrder: 0,
        type: 1,
        size: 1,
        pageCount: 8,
      ),
    );
  });

  tearDown(() async {
    await appDb.close();
  });

  test(
    'a shared author and tag only load works from the requested directory',
    () async {
      final originalService = localMangaService;
      addTearDown(() => localMangaService = originalService);
      localMangaService = LocalMangaService();
      await MangaDao.insertManga(
        MangaCompanion.insert(
          id: 'm3',
          parentPath: '/other',
          title: '第三本',
          sortOrder: 0,
          type: 1,
          size: 1,
          pageCount: 3,
        ),
      );
      final tag = (await repo.createTag('旅行', 0xFF1D9BF0)).okValue!;
      for (final (id, path) in [('m1', '/books'), ('m3', '/other')]) {
        localMangaService.settingPath2Mangas[path] = [
          model.Manga(
            id: MangaId(id),
            path: '$path/$id',
            title: id,
            size: 1,
            lastReadPage: 0,
            pageCount: 3,
            groupName: 'group',
            cover: const LocalImage(path: 'cover.jpg'),
          ),
        ];
        await repo.replaceMangaTags(id, [tag.id]);
        await repo.setManualAuthor(id, '林夏');
      }
      final author = (await repo.listAuthors(['/books'])).okValue!.single;
      expect(author.count, 1);
      final tagged = await repo.loadCategoryMangas(
        parentPath: '/other',
        tagId: tag.id,
      );
      expect(tagged.okValue!.single.id.value, 'm3');
      final authored = await repo.loadCategoryMangas(
        parentPath: '/books',
        authorId: author.author.id,
      );
      expect(authored.okValue!.single.id.value, 'm1');
    },
  );

  test('tag names are trimmed and case-insensitive unique', () async {
    final a = await repo.createTag('  Travel ', 0xFF1D9BF0);
    final b = await repo.createTag('travel', 0xFFE85D75);
    expect(a, isA<Ok>());
    expect((a as Ok).value.id, (b as Ok).value.id);
  });

  test('manual author lock survives automatic recognition', () async {
    await repo.setManualAuthor('m1', '手写作者');
    await repo.applyRecognition(
      mangaId: 'm1',
      result: const RecognitionResult(
        author: '林夏',
        title: '海风邮局',
        ruleId: 2,
        ruleName: '作者',
      ),
      overwriteAutomatic: true,
      fillBlanksOnly: false,
    );
    final meta = await repo.loadMetadata(['m1']) as Ok;
    expect(meta.value['m1']!.author!.name, '手写作者');
    expect(meta.value['m1']!.authorSource, AuthorSource.manual);
  });

  test('batch tag diff only changes requested relations', () async {
    final tag = ((await repo.createTag('治愈', 0xFF1D9BF0)) as Ok).value;
    await repo.replaceMangaTags('m1', [tag.id]);
    await repo.applyTagDiff(
      mangaIds: ['m1', 'm2'],
      addOrRemove: {tag.id: true},
    );
    var meta = await repo.loadMetadata(['m1', 'm2']) as Ok;
    expect(meta.value['m2']!.tags.single.id, tag.id);
    await repo.applyTagDiff(
      mangaIds: ['m1', 'm2'],
      addOrRemove: {tag.id: false},
    );
    meta = await repo.loadMetadata(['m1', 'm2']) as Ok;
    expect(meta.value['m1']!.tags, isEmpty);
    expect(meta.value['m2']!.tags, isEmpty);
  });

  test('unused tags stay visible when includeUnused is set', () async {
    final tag = ((await repo.createTag('空标签', 0xFF1D9BF0)) as Ok).value;
    final usedOnly = await repo.listTags(['/books']) as Ok;
    expect(usedOnly.value.where((e) => e.tag.id == tag.id), isEmpty);
    final all = await repo.listTags(['/books'], includeUnused: true) as Ok;
    expect(all.value.singleWhere((e) => e.tag.id == tag.id).count, 0);
  });

  test('unmatched recognition keeps the original title', () async {
    await repo.applyRecognition(
      mangaId: 'm1',
      result: const RecognitionResult(title: '[林夏] 海风邮局'),
      overwriteAutomatic: true,
      fillBlanksOnly: false,
    );
    final meta = await repo.loadMetadata(['m1']) as Ok;
    expect(meta.value['m1']!.parsedTitle, isNull);
    expect(meta.value['m1']!.author, isNull);
  });

  test('restore auto recognition clears unmatched manual author', () async {
    await repo.setManualAuthor('m2', '林夏');
    await repo.restoreAutoAuthor('m2', const RecognitionResult(title: '第二本'));
    final meta = await repo.loadMetadata(['m2']) as Ok;
    expect(meta.value['m2']!.author, isNull);
    expect(meta.value['m2']!.authorSource, AuthorSource.unrecognized);
  });

  test('restore auto recognition clears previously parsed fields', () async {
    await repo.applyRecognition(
      mangaId: 'm1',
      result: const RecognitionResult(
        author: '林夏',
        title: '海风邮局',
        circle: '青屿社',
        ruleId: 1,
        ruleName: '社团与作者',
      ),
      overwriteAutomatic: true,
      fillBlanksOnly: false,
    );
    await repo.setManualAuthor('m1', '手写作者');
    await repo.restoreAutoAuthor('m1', const RecognitionResult());
    var meta = await repo.loadMetadata(['m1']) as Ok;
    expect(meta.value['m1']!.author, isNull);
    expect(meta.value['m1']!.authorSource, AuthorSource.unrecognized);
    expect(meta.value['m1']!.parsedTitle, isNull);
    expect(meta.value['m1']!.circle, isNull);
    expect(meta.value['m1']!.matchedRuleId, isNull);

    await repo.applyRecognition(
      mangaId: 'm1',
      result: const RecognitionResult(title: '[林夏] 海风邮局'),
      overwriteAutomatic: true,
      fillBlanksOnly: false,
    );
    meta = await repo.loadMetadata(['m1']) as Ok;
    expect(meta.value['m1']!.author, isNull);
    expect(meta.value['m1']!.parsedTitle, isNull);
    expect(meta.value['m1']!.circle, isNull);
    expect(meta.value['m1']!.matchedRuleId, isNull);
  });

  test(
    'restore uses built-in IDs after editing and reordering both rules',
    () async {
      final original = (await repo.listRules()).okValue!;
      expect(original.map((r) => r.id), [
        AuthorRuleDefaults.circleAuthorId,
        AuthorRuleDefaults.authorId,
      ]);
      await repo.reorderRules(original.reversed.map((r) => r.id).toList());
      for (final rule in original) {
        final other = original.singleWhere((r) => r.id != rule.id);
        await repo.updateRule(
          rule.id,
          name: '改名',
          pattern: other.pattern,
          enabled: false,
        );
        expect((await repo.restoreBuiltInRule(rule.id)).isOk, isTrue);
      }
      final restored = (await repo.listRules()).okValue!;
      expect(restored.map((r) => r.id), original.reversed.map((r) => r.id));
      for (final rule in restored) {
        final expected = original.singleWhere((r) => r.id == rule.id);
        expect(rule.name, expected.name);
        expect(rule.pattern, expected.pattern);
        expect(rule.enabled, isTrue);
      }
    },
  );

  test('recognition errors never unlock a manual author', () async {
    await repo.setManualAuthor('m1', '手写作者');
    final result = await repo.restoreAutoAuthor(
      'm1',
      const RecognitionResult(error: '识别超时'),
    );
    expect(result.isErr, isTrue);
    final meta = (await repo.loadMetadata(['m1'])).okValue!['m1']!;
    expect(meta.authorSource, AuthorSource.manual);
    expect(meta.author?.name, '手写作者');
  });

  test('deleting a tag keeps manga rows', () async {
    final tag = ((await repo.createTag('短篇', 0xFF1D9BF0)) as Ok).value;
    await repo.replaceMangaTags('m1', [tag.id]);
    await repo.deleteTag(tag.id);
    expect(await MangaDao.getManga('m1') != null, isTrue);
    final meta = await repo.loadMetadata(['m1']) as Ok;
    expect(meta.value['m1']!.tags, isEmpty);
  });
}
