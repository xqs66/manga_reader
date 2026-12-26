import 'dart:io';

import 'package:archive/archive.dart' as a;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/core/repository/manga_repository_impl.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/database/database.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_deletion.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:path/path.dart' as p;

class _FailInheritRepo extends MetadataRepositoryImpl {
  @override
  Future<Result<void>> inheritMergedTags({
    required String targetId,
    required List<String> sourceIds,
  }) async => const Err('合并标签失败');
}

class _FailAttachRepo extends MetadataRepositoryImpl {
  @override
  Future<Result<List<Manga>>> attachMetadata(List<Manga> mangas) async =>
      const Err('加载元数据失败');
}

Future<void> _linkDir(String linkPath, String targetPath) async {
  try {
    await Link(linkPath).create(targetPath);
    return;
  } catch (_) {}
  if (!Platform.isWindows) {
    fail('could not create directory link');
  }
  final result = await Process.run('cmd', [
    '/c',
    'mklink',
    '/J',
    linkPath,
    targetPath,
  ]);
  if (result.exitCode != 0) {
    fail('could not create directory junction: ${result.stderr}');
  }
}

List<int> _firstBytes(String path) => File(path).readAsBytesSync();

List<List<int>> _zipPageBytes(File zip) {
  final archive = a.ZipDecoder().decodeBytes(zip.readAsBytesSync());
  final files =
      archive.files.where((f) => f.name.toLowerCase().endsWith('.jpg')).toList()
        ..sort((x, y) => x.name.compareTo(y.name));
  return [for (final file in files) file.content as List<int>];
}

void main() {
  late Directory root;
  late Directory first;
  late Directory second;
  late LocalMangaService service;
  late MangaRepositoryImpl repo;
  late Manga mangaA;
  late Manga mangaB;

  setUp(() async {
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    root = await Directory.systemTemp.createTemp('reader-merge-');
    first = await Directory(p.join(root.path, 'a')).create();
    second = await Directory(p.join(root.path, 'b')).create();
    await File(p.join(first.path, '1.jpg')).writeAsBytes([1]);
    await File(p.join(second.path, '1.jpg')).writeAsBytes([2]);
    service = LocalMangaService();
    repo = MangaRepositoryImpl(service);
    mangaA = (await service.loadManga(first))!;
    mangaB = (await service.loadManga(second))!;
    final tags = MetadataRepositoryImpl();
    final travel = ((await tags.createTag('旅行', 0xFF1D9BF0)) as Ok).value;
    final heal = ((await tags.createTag('治愈', 0xFFE85D75)) as Ok).value;
    await tags.replaceMangaTags(mangaA.id.value, [travel.id]);
    await tags.replaceMangaTags(mangaB.id.value, [heal.id]);
    mangaA = (await service.loadManga(first))!;
    mangaB = (await service.loadManga(second))!;
  });

  tearDown(() async {
    await appDb.close();
    final alias = Link(p.join(root.path, 'alias'));
    if (await alias.exists()) await alias.delete();
    await root.delete(recursive: true);
  });

  test(
    'failed metadata deletion preserves files and links and reports batch failure',
    () async {
      final id = mangaA.id.value;
      await metadataRepo.setManualAuthor(id, '保留');
      await appDb.customStatement("""
      CREATE TRIGGER fail_cleanup BEFORE DELETE ON manga_authors
      BEGIN SELECT RAISE(ABORT, 'cleanup failed'); END
    """);
      final result = await repo.deleteMangas([
        mangaA,
        mangaB,
      ], showToast: false);
      expect(result.isErr, isTrue);
      expect(result.deletedIds([mangaA, mangaB]), {mangaB.id});
      expect(await first.exists(), isTrue);
      expect(await second.exists(), isFalse);
      expect(await MangaDao.getManga(mangaB.id.value), isNull);
      final retained = (await metadataRepo.loadMetadata([id])).okValue![id]!;
      expect(retained.author?.name, '保留');
      expect(retained.tags.single.name, '旅行');

      await appDb.customStatement('DROP TRIGGER fail_cleanup');
      expect(
        (await repo.deleteMangas([mangaA], showToast: false)).isOk,
        isTrue,
      );
      await first.create();
      await File(p.join(first.path, 'new.jpg')).writeAsBytes([9]);
      final replacement = (await service.loadManga(first))!;
      expect(replacement.authorName, isNull);
      expect(replacement.metadata!.tags, isEmpty);
    },
  );

  test(
    'row deletion failure rolls back metadata cleanup before removing files',
    () async {
      await appDb.customStatement("""
      CREATE TRIGGER fail_row BEFORE DELETE ON manga
      BEGIN SELECT RAISE(ABORT, 'delete failed'); END
    """);
      expect((await repo.deleteManga(mangaA)).isErr, isTrue);
      expect(await first.exists(), isTrue);
      final retained = (await service.loadManga(first))!;
      expect(retained.metadata!.tags.single.name, '旅行');
    },
  );

  test('repository merge inherits the union of source tags', () async {
    final output = Directory(p.join(root.path, 'merged'));
    final result = await repo.mergeMangas([mangaA, mangaB], output);
    expect(result, isA<Ok<Manga>>());
    final names = (result as Ok<Manga>).value.metadata!.tags.map((e) => e.name);
    expect(names, containsAll(['旅行', '治愈']));
  });

  test('failed tag inherit reports merge error and keeps sources', () async {
    final original = metadataRepo;
    addTearDown(() => metadataRepo = original);
    metadataRepo = _FailInheritRepo();
    final output = Directory(p.join(root.path, 'merged-fail'));
    final result = await repo.mergeMangas([mangaA, mangaB], output);
    expect(result, isA<Err<Manga>>());
    expect(await first.exists(), isTrue);
    expect(await second.exists(), isTrue);
    expect(await output.exists(), isFalse);
    expect(await MangaDao.getManga(mangaA.id.value), isNotNull);
    expect(await MangaDao.getManga(mangaB.id.value), isNotNull);
    expect((await MangaDao.getAllMangas()).length, 2);
  });

  test('merge rejects output inside a source manga folder', () async {
    final nested = Directory(p.join(first.path, 'C'));
    final result = await repo.mergeMangas([mangaA, mangaB], nested);
    expect(result, isA<Err<Manga>>());
    expect(await first.exists(), isTrue);
    expect(await nested.exists(), isFalse);
    expect(await File(p.join(first.path, '1.jpg')).exists(), isTrue);
  });

  test('zip retry after rollback reads the new page order', () async {
    final original = metadataRepo;
    addTearDown(() => metadataRepo = original);
    metadataRepo = _FailInheritRepo();
    final output = Directory(p.join(root.path, '合集'));
    final failed = await repo.mergeMangas(
      [mangaA, mangaB],
      output,
      outputAsZip: true,
    );
    expect(failed, isA<Err<Manga>>());
    expect(await File('${output.path}.zip').exists(), isFalse);

    metadataRepo = original;
    final retried = await repo.mergeMangas(
      [mangaB, mangaA],
      output,
      outputAsZip: true,
    );
    expect(retried, isA<Ok<Manga>>());
    final zip = File('${output.path}.zip');
    expect(_zipPageBytes(zip), [
      [2],
      [1],
    ]);
    final collection = (retried as Ok<Manga>).value;
    final images = await service.getMangaImagesAsync(collection);
    expect(images.map((e) => _firstBytes(e.path!)).toList(), [
      [2],
      [1],
    ]);

    final again = await repo.mergeMangas([
      collection,
    ], Directory(p.join(root.path, 'again')));
    expect(again, isA<Ok<Manga>>());
    final mergedPages = service.getMangaImages((again as Ok<Manga>).value);
    expect(mergedPages.map((e) => _firstBytes(e.path!)).toList(), [
      [2],
      [1],
    ]);
  });

  test('replacing a zip in place refreshes cached pages', () async {
    final output = Directory(p.join(root.path, '合集'));
    final firstMerge = await repo.mergeMangas(
      [mangaA, mangaB],
      output,
      outputAsZip: true,
    );
    expect(firstMerge, isA<Ok<Manga>>());
    final collection = (firstMerge as Ok<Manga>).value;
    await service.getMangaImagesAsync(collection);

    final swappedOut = Directory(p.join(root.path, 'swapped'));
    final swapped = await repo.mergeMangas(
      [mangaB, mangaA],
      swappedOut,
      outputAsZip: true,
    );
    expect(swapped, isA<Ok<Manga>>());
    await File('${swappedOut.path}.zip').copy('${output.path}.zip');

    final images = await service.getMangaImagesAsync(collection);
    expect(images.map((e) => _firstBytes(e.path!)).toList(), [
      [2],
      [1],
    ]);
  });

  test('recreating a zip at the same path refreshes cached pages', () async {
    final output = Directory(p.join(root.path, '合集'));
    final firstMerge = await repo.mergeMangas(
      [mangaA, mangaB],
      output,
      outputAsZip: true,
    );
    expect(firstMerge, isA<Ok<Manga>>());
    final collection = (firstMerge as Ok<Manga>).value;
    await service.getMangaImagesAsync(collection);
    await service.deleteManga(collection, showToast: false);

    final retried = await repo.mergeMangas(
      [mangaB, mangaA],
      output,
      outputAsZip: true,
    );
    expect(retried, isA<Ok<Manga>>());
    final images = await service.getMangaImagesAsync(
      (retried as Ok<Manga>).value,
    );
    expect(images.map((e) => _firstBytes(e.path!)).toList(), [
      [2],
      [1],
    ]);
  });

  test('merge rejects output through a directory link into a source', () async {
    final aliasPath = p.join(root.path, 'alias');
    await _linkDir(aliasPath, first.path);
    final nested = Directory(p.join(aliasPath, '合集'));
    final result = await repo.mergeMangas([mangaA, mangaB], nested);
    expect(result, isA<Err<Manga>>());
    expect(await first.exists(), isTrue);
    expect(await Directory(p.join(first.path, '合集')).exists(), isFalse);
    expect(await File(p.join(first.path, '1.jpg')).exists(), isTrue);
  });

  test('folder merge rolls back when metadata attach fails', () async {
    final original = metadataRepo;
    addTearDown(() => metadataRepo = original);
    metadataRepo = _FailAttachRepo();
    final output = Directory(p.join(root.path, 'merged-attach'));
    final result = await repo.mergeMangas([mangaA, mangaB], output);
    expect(result, isA<Err<Manga>>());
    expect(await first.exists(), isTrue);
    expect(await second.exists(), isTrue);
    expect(await output.exists(), isFalse);
    expect((await MangaDao.getAllMangas()).length, 2);
  });
}
