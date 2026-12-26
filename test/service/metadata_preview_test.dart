import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/core/enums/author_source.dart';
import 'package:manga_reader/models/author_rule.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/database/database.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/service/metadata_sync_service.dart';

class _BrokenRules extends MetadataRepositoryImpl {
  @override
  Future<Result<List<AuthorRule>>> listRules() async => const Err('加载识别规则失败');
}

void main() {
  late MetadataRepositoryImpl repo;

  setUp(() async {
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    repo = MetadataRepositoryImpl();
    await MangaDao.insertManga(
      MangaCompanion.insert(
        id: 'old',
        parentPath: '/books',
        title: '[林夏] 海风邮局',
        sortOrder: 0,
        type: 1,
        size: 1,
        pageCount: 10,
      ),
    );
  });

  tearDown(() async {
    await appDb.close();
  });

  test('rule read errors stop preview, apply and manual restore', () async {
    await repo.setManualAuthor('old', '保留');
    final original = metadataRepo;
    addTearDown(() => metadataRepo = original);
    metadataRepo = _BrokenRules();
    final preview = await metadataSyncService.previewReRecognize();
    expect(preview.errMessage, '加载识别规则失败');
    final applied = await metadataSyncService.applyReRecognize(
      overwriteAutomatic: true,
    );
    expect(applied.isErr, isTrue);
    final restored = await metadataSyncService.restoreAutoAuthor('old');
    expect(restored.errMessage, '加载识别规则失败');
    final meta = (await repo.loadMetadata(['old'])).okValue!['old']!;
    expect(meta.authorSource, AuthorSource.manual);
    expect(meta.author?.name, '保留');
  });

  test(
    'auto restore rolls back author link if saving the manga fails',
    () async {
      await repo.setManualAuthor('old', '保留');
      await appDb.customStatement("""
      CREATE TRIGGER fail_save BEFORE UPDATE ON manga
      BEGIN SELECT RAISE(ABORT, 'save failed'); END
    """);
      final restored = await metadataSyncService.restoreAutoAuthor('old');
      expect(restored.isErr, isTrue);
      final meta = (await repo.loadMetadata(['old'])).okValue!['old']!;
      expect(meta.authorSource, AuthorSource.manual);
      expect(meta.author?.name, '保留');
      await appDb.customStatement('DROP TRIGGER fail_save');
      expect((await metadataSyncService.restoreAutoAuthor('old')).isOk, isTrue);
      final after = (await repo.loadMetadata(['old'])).okValue!['old']!;
      expect(after.authorSource, AuthorSource.automatic);
      expect(after.author?.name, '林夏');
      expect(after.parsedTitle, '海风邮局');
    },
  );

  test(
    'a successful unmatched restore unlocks a manually cleared author',
    () async {
      await repo.setManualAuthor('old', '');
      for (final rule in (await repo.listRules()).okValue!) {
        await repo.updateRule(rule.id, enabled: false);
      }
      expect((await metadataSyncService.restoreAutoAuthor('old')).isOk, isTrue);
      final meta = (await repo.loadMetadata(['old'])).okValue!['old']!;
      expect(meta.authorSource, AuthorSource.unrecognized);
      expect(meta.author, isNull);
    },
  );

  test('preview counts authors that overwrite would clear', () async {
    await metadataSyncService.recognizeIds(['old'], fillBlanksOnly: true);
    final before = await repo.loadMetadata(['old']) as Ok;
    expect(before.value['old']!.author!.name, '林夏');

    final rules = (await repo.listRules() as Ok).value;
    for (final rule in rules) {
      await repo.updateRule(rule.id, enabled: false);
    }

    final preview = (await metadataSyncService.previewReRecognize()).okValue!;
    expect(preview.unmatched, 1);
    expect(preview.cleared, 1);
    expect(preview.changed, 0);
  });
}
