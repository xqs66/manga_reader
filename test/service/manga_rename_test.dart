import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart' as a;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/database/database.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory source;
  late File journal;
  late LocalMangaService service;
  late Manga book;

  setUp(() async {
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    root = await Directory.systemTemp.createTemp('reader-rename-');
    journal = File(p.join(root.path, 'rename.json'));
    service = LocalMangaService(renameJournal: journal);
    source = await Directory(p.join(root.path, '[旧作者] 旧书')).create();
    await File(p.join(source.path, '1.jpg')).writeAsBytes([1]);
    await File(p.join(source.path, '2.jpg')).writeAsBytes([2]);
    book = (await service.loadManga(source))!;
    service.settingPath2Mangas[root.path] = [book];
  });

  tearDown(() async {
    await appDb.close();
    await root.delete(recursive: true);
  });

  test(
    'folder rename keeps manual author, tags, group and history on rescan',
    () async {
      final id = book.id.value;
      final readTime = DateTime(2025, 2, 2);
      await MangaDao.saveProgress(id, 1, readTime);
      await MangaDao.updateManga(
        MangaCompanion(id: Value(id), groupName: const Value('收藏')),
      );
      final tag = (await metadataRepo.createTag('旅行', 0xFF1D9BF0)).okValue!;
      await metadataRepo.replaceMangaTags(id, [tag.id]);
      await metadataRepo.setManualAuthor(id, '手动作者');

      final result = await service.renameManga(
        book,
        ' [新作者] 新书 ',
        service.getMangaImages(book),
      );
      expect(result.isOk, isTrue, reason: result.toString());
      final renamed = result.okValue!;
      final path = p.join(root.path, '[新作者] 新书');
      expect(renamed.manga.id, MangaId.fromPath(path));
      expect(source.existsSync(), isFalse);
      expect(await MangaDao.getManga(id), isNull);
      expect(service.settingPath2Mangas[root.path]!.single, renamed.manga);
      expect(renamed.images.last.path, p.join(path, '2.jpg'));
      expect(File(renamed.images.last.path!).readAsBytesSync(), [2]);
      final scanned = (await service.loadManga(Directory(path)))!;
      expect(scanned.title, '[新作者] 新书');
      expect(scanned.lastReadPage, 1);
      expect(scanned.lastReadTime, readTime);
      expect(scanned.groupName, '收藏');
      expect(scanned.metadata!.tags.single.id, tag.id);
      expect(scanned.authorName, '手动作者');
      expect(scanned.metadata!.parsedTitle, '新书');
      expect(
        (await MangaDao.getManga(scanned.id.value))!.coverPath,
        scanned.cover.path,
      );
      expect(journal.existsSync(), isFalse);
    },
  );

  test(
    'automatic author is replaced or cleared when the new title changes',
    () async {
      for (final author in ['甲', '乙', null]) {
        final title = author == null ? '无署名' : '[$author] 作品';
        final result = await service.renameManga(
          book,
          title,
          service.getMangaImages(book),
        );
        book = result.okValue!.manga;
        expect(book.authorName, author);
        expect(book.metadata?.parsedTitle, author == null ? null : '作品');
      }
    },
  );

  for (final suffix in ['.zip', '.cbz', '.epub']) {
    test(
      'rename preserves $suffix, page order and nested archive names',
      () async {
        final archive = a.Archive()
          ..addFile(a.ArchiveFile('chapter/2.jpg', 1, [2]))
          ..addFile(a.ArchiveFile('chapter/1.jpg', 1, [1]));
        final file = File(p.join(root.path, 'before$suffix'));
        final target = p.join(root.path, 'after$suffix');
        addTearDown(() async {
          await service.clearArchiveCache(file.path);
          await service.clearArchiveCache(target);
        });
        final bytes = a.ZipEncoder().encode(archive);
        await file.writeAsBytes(bytes);
        final original = (await service.loadManga(Directory(file.path)))!;
        final images = await service.getMangaImagesAsync(original);
        // Simulate a partially evicted temp directory on one of the formats.
        if (suffix == '.cbz') await File(images.last.path!).delete();
        final result = await service.renameManga(original, 'after', images);
        expect(result.isOk, isTrue, reason: result.toString());
        final renamed = result.okValue!;
        expect(renamed.manga.path, target);
        expect(renamed.manga.title, 'after');
        expect(file.existsSync(), isFalse);
        expect(File(target).readAsBytesSync(), bytes);
        expect(File(images.last.path!).existsSync(), isFalse);
        expect(renamed.images.last.archiveEntryName, 'chapter/2.jpg');
        expect(File(renamed.images.last.path!).readAsBytesSync(), [2]);
        expect(File(renamed.manga.cover.path!).readAsBytesSync(), [1]);
        expect(
          (await service.loadManga(Directory(target)))!.id,
          renamed.manga.id,
        );
      },
    );
  }

  test('a second rename cannot race the first move', () async {
    final images = service.getMangaImages(book);
    final first = service.renameManga(book, 'first', images);
    final second = await service.renameManga(book, 'second', images);
    expect(second.errMessage, AppStrings.renameBusy);
    expect((await first).isOk, isTrue);
    expect(Directory(p.join(root.path, 'second')).existsSync(), isFalse);
  });

  test('invalid names and existing targets never overwrite a book', () async {
    for (final name in [
      '',
      '..',
      '../escape',
      r'a\b',
      'a?',
      'test.',
      'dir.zip',
      'nul',
    ]) {
      expect(
        (await service.renameManga(book, name, [])).errMessage,
        AppStrings.invalidMangaName,
      );
    }
    final file = await File(
      p.join(root.path, 'taken'),
    ).writeAsString('untouched');
    expect(
      (await service.renameManga(book, 'taken', [])).errMessage,
      AppStrings.mangaNameTaken,
    );
    expect(file.readAsStringSync(), 'untouched');
    await file.delete();
    final next = MangaId.fromPath(file.path);
    await MangaDao.insertManga(
      MangaCompanion.insert(
        id: next.value,
        title: 'taken',
        parentPath: root.path,
        type: 1,
        pageCount: 1,
        size: 1,
        sortOrder: 0,
      ),
    );
    expect(
      (await service.renameManga(book, 'taken', [])).errMessage,
      AppStrings.mangaNameTaken,
    );
    expect(source.existsSync(), isTrue);
    expect(await MangaDao.getManga(book.id.value), isNotNull);
  });

  test(
    'a failed cover write after moving rolls back disk and database',
    () async {
      await appDb.customStatement("""
      CREATE TRIGGER fail_cover BEFORE UPDATE OF cover_path ON manga
      BEGIN SELECT RAISE(ABORT, 'cover failed'); END
    """);
      final result = await service.renameManga(
        book,
        '新书',
        service.getMangaImages(book),
      );
      expect(result.isErr, isTrue);
      expect(File(book.cover.path!).existsSync(), isTrue);
      final target = p.join(root.path, '新书');
      expect(Directory(target).existsSync(), isFalse);
      expect(await MangaDao.getManga(MangaId.fromPath(target).value), isNull);
      expect((await MangaDao.getManga(book.id.value))!.title, book.title);
      expect(service.settingPath2Mangas[root.path]!.single, book);
      expect(journal.existsSync(), isFalse);
    },
  );

  test('startup leaves a committed rename in place', () async {
    final result = await service.renameManga(
      book,
      '新书',
      service.getMangaImages(book),
    );
    final renamed = result.okValue!.manga;
    await journal.writeAsString(
      jsonEncode({
        'from': source.path,
        'to': renamed.path,
        'modified': Directory(
          renamed.path,
        ).statSync().modified.microsecondsSinceEpoch,
      }),
    );
    await service.recoverPendingRename();
    expect(source.existsSync(), isFalse);
    expect(File(renamed.cover.path!).existsSync(), isTrue);
    expect(journal.existsSync(), isFalse);
  });

  test('startup restores an interrupted move before scanning', () async {
    final target = p.join(root.path, '新书');
    await journal.writeAsString(
      jsonEncode({
        'from': source.path,
        'to': target,
        'modified': source.statSync().modified.microsecondsSinceEpoch,
      }),
    );
    await source.rename(target);
    await service.recoverPendingRename();
    expect(File(book.cover.path!).existsSync(), isTrue);
    expect(Directory(target).existsSync(), isFalse);
    expect(journal.existsSync(), isFalse);
  });
}
