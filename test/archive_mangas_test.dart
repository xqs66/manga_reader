import 'dart:io';

import 'package:archive/archive.dart' as a;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/database/database.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:path/path.dart' as p;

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
