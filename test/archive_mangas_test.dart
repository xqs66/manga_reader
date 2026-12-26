import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart' as a;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/database/database.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:path/path.dart' as p;

class _ObservedArchive extends Fake implements File {
  final File file;
  int fullReads = 0;
  List<int>? replacement;

  _ObservedArchive(this.file);

  @override
  String get path => file.path;
  @override
  int lengthSync() => file.lengthSync();
  @override
  FileStat statSync() => file.statSync();
  @override
  Future<RandomAccessFile> open({FileMode mode = FileMode.read}) =>
      file.open(mode: mode);

  @override
  Uint8List readAsBytesSync() {
    fullReads++;
    return file.readAsBytesSync();
  }

  @override
  Future<Uint8List> readAsBytes() async {
    fullReads++;
    final bytes = await file.readAsBytes();
    if (replacement != null) {
      final modified = await file.lastModified();
      await file.writeAsBytes(replacement!);
      await file.setLastModified(modified);
      replacement = null;
    }
    return bytes;
  }
}

class _FailMigrateRepo extends MetadataRepositoryImpl {
  @override
  Future<Result<void>> migrateMetadata(String fromId, String toId) async =>
      const Err('迁移元数据失败');
}

void main() {
  late Directory root;
  late Directory source;
  late LocalMangaService service;
  late File zip;
  late Manga manga;

  setUp(() async {
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    root = await Directory.systemTemp.createTemp('reader-archive-');
    source = await Directory(p.join(root.path, 'book')).create();
    await File(p.join(source.path, '图 1.jpg')).writeAsBytes([1, 2]);
    await File(p.join(source.path, '图 2.jpg')).writeAsBytes([3, 4]);
    zip = File('${source.path}.zip');
    service = LocalMangaService();
    manga = (await service.loadManga(source))!;
    service.settingPath2Mangas[root.path] = [manga];
  });

  tearDown(() async {
    await appDb.close();
    final cache = Directory(
      p.join(
        Directory.systemTemp.path,
        'manga_reader',
        MangaId.fromPath(zip.path).value,
      ),
    );
    if (await cache.exists()) await cache.delete(recursive: true);
    await root.delete(recursive: true);
  });

  test(
    'archive preserves reading history, group and page contents on rescan',
    () async {
      final time = DateTime(2025, 3, 8);
      await MangaDao.saveProgress(manga.id.value, 1, time);
      final repo = MetadataRepositoryImpl();
      final tag = ((await repo.createTag('旅行', 0xFF1D9BF0)) as Ok).value;
      await repo.replaceMangaTags(manga.id.value, [tag.id]);
      await repo.setManualAuthor(manga.id.value, '林夏');
      final updated = (await service.loadManga(
        source,
      ))!.copyWith(groupName: '收藏');
      expect(await service.archiveMangasInPlace([updated]), 1);
      expect(await source.exists(), isFalse);
      expect(await MangaDao.getManga(manga.id.value), isNull);
      final archived = (await service.loadManga(Directory(zip.path)))!;
      expect(archived.lastReadTime, time);
      expect(archived.lastReadPage, 1);
      expect(archived.groupName, '收藏');
      expect(archived.authorName, '林夏');
      expect(archived.metadata!.tags.single.name, '旅行');
      expect(service.settingPath2Mangas[root.path]!.single.id, archived.id);
      final pages = await service.getMangaImagesAsync(archived);
      expect(await File(pages.first.path!).readAsBytes(), [1, 2]);
      expect(await File(pages.last.path!).readAsBytes(), [3, 4]);
    },
  );

  test(
    'archive skips mixed directories and leaves every file in place',
    () async {
      final note = await File(
        p.join(source.path, 'notes.txt'),
      ).writeAsString('keep');
      expect(await service.archiveMangasInPlace([manga]), 0);
      expect(await note.readAsString(), 'keep');
      expect(await source.list().length, 3);
      expect(await zip.exists(), isFalse);
    },
  );

  test('ZIP pages in different chapters keep their own files', () async {
    final archive = a.Archive()
      ..addFile(a.ArchiveFile('第1话/1.jpg', 1, [1]))
      ..addFile(a.ArchiveFile('第2话/1.jpg', 1, [2]));
    await zip.writeAsBytes(a.ZipEncoder().encode(archive));
    final book = (await service.loadManga(Directory(zip.path)))!;
    expect(book.pageCount, 2);
    final images = await service.getMangaImagesAsync(book);
    expect(await File(images.first.path!).readAsBytes(), [1]);
    final second = File(images.last.path!);
    expect(await second.readAsBytes(), [2]);
    await second.parent.delete(recursive: true);
    final syncImages = service.getMangaImages(book);
    expect(await File(syncImages.last.path!).readAsBytes(), [2]);
  });

  test(
    'a mismatched cover is not cached under the original directory',
    () async {
      final archive = a.Archive()
        ..addFile(a.ArchiveFile.noCompress('1.jpg', 2, [1, 2]));
      final original = a.ZipEncoder().encode(archive);
      final modified = Uint8List.fromList(original);
      final header = ByteData.sublistView(modified);
      final payload =
          30 +
          header.getUint16(26, Endian.little) +
          header.getUint16(28, Endian.little);
      modified[payload] = 9;
      await zip.writeAsBytes(modified);
      expect(await service.loadManga(Directory(zip.path)), isNull);

      await zip.writeAsBytes(original);
      final book = (await service.loadManga(Directory(zip.path)))!;
      expect(await File(book.cover.path!).readAsBytes(), [1, 2]);
    },
  );

  for (final extension in ['zip', 'cbz', 'epub']) {
    test(
      '$extension scans skip full reads and isolate mid-read replacements',
      () async {
        List<int> encode(int first, int last) => a.ZipEncoder().encode(
          a.Archive()
            ..addFile(a.ArchiveFile.noCompress('chapter/1.jpg', 1, [first]))
            ..addFile(a.ArchiveFile.noCompress('chapter/2.jpg', 1, [last])),
        );
        final file = File('${source.path}.$extension');
        await file.writeAsBytes(encode(1, 2));
        addTearDown(() => service.clearArchiveCache(file.path));
        final observed = _ObservedArchive(file);
        final outer = Zone.current;
        await IOOverrides.runZoned(
          () async {
            final book = (await service.loadManga(Directory(file.path)))!;
            final warm = (await service.loadManga(Directory(file.path)))!;
            expect(warm.cover.path, book.cover.path);
            expect(observed.fullReads, 0);
            observed.replacement = encode(2, 1);
            expect(observed.replacement!.length, file.lengthSync());
            final old = await service.getMangaImagesAsync(book);
            expect(observed.fullReads, 1);
            expect(old.first.path, book.cover.path);
            expect(old.last.archiveEntryName, 'chapter/2.jpg');
            expect(File(old.last.path!).readAsBytesSync(), [2]);

            final updated = service.getMangaImages(book);
            expect(observed.fullReads, 2);
            expect(updated.first.path, isNot(old.first.path));
            expect(File(updated.first.path!).readAsBytesSync(), [2]);
            expect(File(updated.last.path!).readAsBytesSync(), [1]);
            final rescanned = (await service.loadManga(Directory(file.path)))!;
            expect(rescanned.cover.path, updated.first.path);
            expect(observed.fullReads, 2);

            final merged = (await service.mergeMangas([
              book,
            ], Directory(p.join(root.path, 'merged'))))!;
            final pages = await service.getMangaImagesAsync(merged);
            expect(File(pages.first.path!).readAsBytesSync(), [2]);
            expect(File(pages.last.path!).readAsBytesSync(), [1]);
          },
          createFile: (path) =>
              path == file.path ? observed : outer.run(() => File(path)),
        );
      },
    );
  }

  test('failed metadata migrate keeps the source folder and tags', () async {
    final originalRepo = metadataRepo;
    addTearDown(() => metadataRepo = originalRepo);
    final repo = MetadataRepositoryImpl();
    final tag = ((await repo.createTag('旅行', 0xFF1D9BF0)) as Ok).value;
    await repo.replaceMangaTags(manga.id.value, [tag.id]);
    metadataRepo = _FailMigrateRepo();
    expect(await service.archiveMangasInPlace([manga]), 0);
    expect(await source.exists(), isTrue);
    expect(await zip.exists(), isFalse);
    expect(await MangaDao.getManga(manga.id.value), isNotNull);
    final meta = await repo.loadMetadata([manga.id.value]) as Ok;
    expect(meta.value[manga.id.value]!.tags.single.name, '旅行');
  });

  test('archive and failed merge leave an existing ZIP untouched', () async {
    await zip.writeAsString('existing');
    expect(await service.archiveMangasInPlace([manga]), 0);
    expect(await source.list().length, 2);
    final other = Directory(p.join(root.path, 'other'));
    final otherZip = await File('${other.path}.zip').writeAsString('other');
    await expectLater(
      service.mergeMangas([manga], other, outputAsZip: true),
      throwsA(isA<FileSystemException>()),
    );
    expect(await otherZip.readAsString(), 'other');
    expect(await zip.readAsString(), 'existing');
  });
}
