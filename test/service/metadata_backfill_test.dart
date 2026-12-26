import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/database/database.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/service/metadata_sync_service.dart';
import 'package:manga_reader/service/storage_service.dart';
import 'package:manga_reader/settings/metadata_setting.dart';

class _Storage extends StorageService {
  final values = <String, dynamic>{};

  @override
  T? read<T>(String key) => values[key] as T?;

  @override
  Future<void> write(String key, dynamic value) async {
    values[key] = value;
  }
}

void main() {
  final originalStorage = storageService;
  final originalSetting = metadataSetting;
  late MetadataRepositoryImpl repo;

  setUp(() async {
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    storageService = _Storage();
    metadataSetting = MetadataSetting();
    await metadataSetting.doInit();
    metadataSyncService.lastBackfillSummary.value = null;
    repo = MetadataRepositoryImpl();
    await MangaDao.insertManga(MangaCompanion.insert(
      id: 'old',
      parentPath: '/books',
      title: '[林夏] 海风邮局',
      sortOrder: 0,
      type: 1,
      size: 1,
      pageCount: 10,
    ));
    await MangaDao.insertManga(MangaCompanion.insert(
      id: 'plain',
      parentPath: '/books',
      title: '普通标题',
      sortOrder: 1,
      type: 1,
      size: 1,
      pageCount: 8,
    ));
  });

  tearDown(() async {
    await appDb.close();
    storageService = originalStorage;
    metadataSetting = originalSetting;
  });

  test('historical backfill runs once and counts only matched works', () async {
    await metadataSyncService.backfillExisting();
    expect(metadataSetting.historicalBackfillCompleted, isTrue);
    final first = await repo.loadMetadata(['old', 'plain']) as Ok;
    expect(first.value['old']!.author!.name, '林夏');
    expect(first.value['plain']!.author, isNull);
    expect(metadataSyncService.lastBackfillSummary.value, contains('1'));

    await MangaDao.insertManga(MangaCompanion.insert(
      id: 'new',
      parentPath: '/books',
      title: '[林夏] 新书',
      sortOrder: 2,
      type: 1,
      size: 1,
      pageCount: 6,
    ));
    await metadataSetting.saveAutoRecognizeNew(false);
    await metadataSyncService.backfillExisting();
    final second = await repo.loadMetadata(['new']) as Ok;
    expect(second.value['new']!.author, isNull);
    expect((await MangaDao.getManga('new'))!.recognitionVersion, 0);
  });

  test('backfill counts only authors actually written', () async {
    await repo.setManualAuthor('old', '手写作者');
    await metadataSyncService.backfillExisting();
    expect(metadataSyncService.lastBackfillSummary.value, isNull);
    final meta = await repo.loadMetadata(['old']) as Ok;
    expect(meta.value['old']!.author!.name, '手写作者');
  });
}
