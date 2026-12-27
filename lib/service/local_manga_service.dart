import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart' as a;
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:xml/xml.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/core/repository/manga_repository.dart' show RenamedManga;
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/database/database.dart';
import 'package:manga_reader/service/metadata_sync_service.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/service/base/service_lifecircle_bean.dart';
import 'package:manga_reader/service/path_service.dart';
import 'package:manga_reader/settings/path_setting.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/constants/constants.dart';
import 'package:manga_reader/core/extensions/file_system_entity_ext.dart';
import 'package:manga_reader/core/utils/file_util.dart';
import 'package:manga_reader/core/utils/manga_format.dart';
import 'package:manga_reader/core/utils/zip_reader.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

import '../models/manga.dart';
import '../models/manga_deletion.dart';
import '../models/manga_id.dart';
import '../core/utils/log_util.dart';

part 'manga_rename.dart';

LocalMangaService localMangaService = LocalMangaService();

class LocalMangaService with ServiceBeanMixin implements ServiceLifeCircleBean {
  LocalMangaService({File? renameJournal}) : _renameJournal = renameJournal;

  final File? _renameJournal;
  Completer<void>? _renameInProgress;
  int _activeScans = 0;

  @override
  List<ServiceLifeCircleBean> get initDependencies => [
        pathService,
        pathSetting,
        metadataSetting,
      ];

  final Map<String, List<Manga>> settingPath2Mangas = {};

  @override
  Future<void> doInit() async {
    await recoverPendingRename();
    await loadMangasInLocalSettingPaths();
  }

  @override
  Future<void> doAfterReady() async {}

  Future<void> loadMangasInLocalSettingPaths() {
    settingPath2Mangas.clear();
    final futures =
        pathSetting.paths.map((p) => loadMangasInDir(Directory(p)));
    return Future.wait(futures);
  }

  /// [concurrency] controls how many mangas are loaded in parallel per batch.
  /// 0 (default) = all at once (for startup where no UI is rendered).
  /// >0 = batched with event-loop yields between batches (for refresh with UI visible).
  Future<List<Manga>> loadMangasInDir(Directory dir, {int concurrency = 0}) async {
    while (_renameInProgress != null) {
      await _renameInProgress!.future;
    }
    _activeScans++;
    try {
      return await _scanDirectory(dir, concurrency);
    } finally {
      _activeScans--;
    }
  }

  Future<List<Manga>> _scanDirectory(Directory dir, int concurrency) async {
    final entities = (await dir.list().toList())
        .where((e) => e is Directory || (e is File && isZipFile(e.path)))
        .toList();
    if (entities.isEmpty) {
      if (pathSetting.paths.contains(dir.path)) {
        settingPath2Mangas[dir.path] = [];
      }
      return [];
    }

    final ids = entities.map((e) => MangaId.fromPath(e.path).value).toList();
    final dbRecords = await MangaDao.getMangasByIds(ids);
    final recordMap = {for (final r in dbRecords) r.id: r};
    final newIds = ids.where((id) => !recordMap.containsKey(id)).toSet();

    final poolSize = concurrency > 0 ? concurrency : entities.length;
    final mangas = <Manga>[];
    for (var i = 0; i < entities.length; i += poolSize) {
      final batch = entities.skip(i).take(poolSize).toList();
      final results = await Future.wait(batch.map((e) =>
        loadManga(
          Directory(e.path),
          dbRecord: recordMap[MangaId.fromPath(e.path).value],
          attachMetadata: false,
        ),
      ));
      for (final m in results) {
        if (m != null) mangas.add(m);
      }
      if (concurrency > 0 && i + poolSize < entities.length) {
        await Future(() {});
      }
    }

    final attached = await metadataSyncService.attachAndRecognizeNew(
      mangas,
      newIds: newIds,
    );
    attached.sort((a, b) => FileUtil.naturalCompare(a.title, b.title));
    if (pathSetting.paths.contains(dir.path)) {
      (settingPath2Mangas[dir.path] ??= []).assignAll(attached);
    }
    return attached;
  }

  Future<List<Manga>> getMangasInDir(Directory dir) async {
    if (settingPath2Mangas.containsKey(dir.path)) {
      return settingPath2Mangas[dir.path]!;
    }
    return loadMangasInDir(dir);
  }

  Future<void> refreshMangasInDir(Directory dir) async {
    await loadMangasInDir(dir, concurrency: 3);
  }

  Future<Manga?> loadManga(
    Directory dirOfManga, {
    MangaData? dbRecord,
    bool attachMetadata = true,
  }) async {
    final Manga? manga;
    if (dirOfManga.path.endsWith('.epub')) {
      manga = await _loadEpubManga(File(dirOfManga.path), dbRecord: dbRecord);
    } else if (isZipFile(dirOfManga.path)) {
      manga = await _loadZipManga(File(dirOfManga.path), dbRecord: dbRecord);
    } else {
      manga = await _loadFolderManga(dirOfManga, dbRecord: dbRecord);
    }
    if (manga == null || !attachMetadata) return manga;
    if (dbRecord == null) {
      final existing = await MangaDao.getManga(manga.id.value);
      if (existing != null &&
          existing.recognitionVersion == 0 &&
          _autoRecognizeEnabled()) {
        await metadataSyncService.recognizeIds(
          [manga.id.value],
          fillBlanksOnly: true,
        );
      }
    }
    final attached = await metadataRepo.attachMetadata([manga]);
    if (attached is Ok<List<Manga>>) return attached.value.first;
    throw Exception(attached.errMessage ?? AppStrings.attachMetadataFailed);
  }

  bool _autoRecognizeEnabled() {
    try {
      return metadataSetting.autoRecognizeNew.value;
    } catch (_) {
      return false;
    }
  }

  bool isZipFile(String path) => isMangaArchive(path);

  Directory _archiveCacheDir(String archivePath) => Directory(
        join(
          Directory.systemTemp.path,
          'manga_reader',
          MangaId.fromPath(archivePath).value,
        ),
      );

  // Each snapshot has its own directory. A late writer for an old archive
  // cannot mark its pages as belonging to the replacement.
  Directory _snapshotDir(File file, String key) =>
      Directory(join(_archiveCacheDir(file.path).path, key));

  Future<void> clearArchiveCache(String path) async {
    final cacheDir = _archiveCacheDir(path);
    if (!await cacheDir.exists()) return;
    try {
      await cacheDir.delete(recursive: true);
    } catch (_) {}
  }

  void clearArchiveCacheSync(String path) {
    final cacheDir = _archiveCacheDir(path);
    if (!cacheDir.existsSync()) return;
    try {
      cacheDir.deleteSync(recursive: true);
    } catch (_) {}
  }

  Future<Manga?> _loadFolderManga(Directory dirOfManga, {MangaData? dbRecord}) async {
    try {
      final mangaId = MangaId.fromPath(dirOfManga.path);
      final mangaRecord = dbRecord ?? await MangaDao.getManga(mangaId.value);

      final imageFiles = (await dirOfManga.list().toList())
          .whereType<File>()
          .where((f) => f.isImageExtension)
          .toList();
      if (imageFiles.isEmpty) return null;
      imageFiles.sort(FileUtil.naturalCompareFileOrDir);

      final countChanged =
          mangaRecord != null && mangaRecord.pageCount != imageFiles.length;
      final coverChanged =
          mangaRecord != null && mangaRecord.coverPath != imageFiles.first.path;
      final totalSize = mangaRecord != null && !countChanged
          ? mangaRecord.size
          : await _calculateTotalSize(imageFiles);

      return _createAndPersistManga(
        mangaId: mangaId,
        path: dirOfManga.path,
        coverPath: imageFiles.first.path,
        title: basename(dirOfManga.path),
        pageCount: imageFiles.length,
        size: totalSize,
        type: 1,
        parentPath: dirOfManga.parent.path,
        mangaRecord: mangaRecord,
        modifiedTime: dirOfManga.statSync().modified,
        shouldUpdate: countChanged || coverChanged,
      );
    } catch (e) {
      LogUtil.e('Failed to load manga from ${dirOfManga.path}', error: e);
      return null;
    }
  }

  Future<String> _cacheCover(File archive, ZipReader reader, ZipEntryMeta entry) async {
    final cover = _cachedImage(
      _snapshotDir(archive, reader.cacheKey),
      entry.name,
      epub: archive.path.endsWith('.epub'),
    );
    if (!await cover.exists()) {
      final bytes = reader.readEntryContent(entry);
      // An in-place rewrite can change the open file after reading its directory.
      if (bytes.length != entry.uncompressedSize || a.getCrc32(bytes) != entry.crc32) {
        throw const FormatException('ZIP cover does not match its directory entry');
      }
      await cover.parent.create(recursive: true);
      await cover.writeAsBytes(bytes);
    }
    return cover.path;
  }

  Future<Manga?> _loadZipManga(File zipFile, {MangaData? dbRecord}) async {
    try {
      final mangaId = MangaId.fromPath(zipFile.path);
      final mangaRecord = dbRecord ?? await MangaDao.getManga(mangaId.value);

      final reader = await ZipReader.open(zipFile);
      String coverPath;
      int pageCount;
      try {
        final imageEntries = reader
            .readEntries()
            .where((e) => _isImageName(e.name))
            .toList()
          ..sort((a, b) => FileUtil.naturalCompare(a.name, b.name));
        if (imageEntries.isEmpty) return null;
        pageCount = imageEntries.length;

        coverPath = await _cacheCover(zipFile, reader, imageEntries.first);
      } finally {
        reader.close();
      }

      return _createAndPersistManga(
        mangaId: mangaId,
        path: zipFile.path,
        coverPath: coverPath,
        title: basenameWithoutExtension(zipFile.path),
        pageCount: pageCount,
        size: zipFile.lengthSync(),
        type: 2,
        parentPath: dirname(zipFile.path),
        mangaRecord: mangaRecord,
        modifiedTime: zipFile.statSync().modified,
        shouldUpdate: mangaRecord != null &&
            (mangaRecord.pageCount != pageCount ||
                mangaRecord.coverPath != coverPath),
      );
    } catch (e) {
      LogUtil.e('Failed to load ZIP manga from ${zipFile.path}', error: e);
      return null;
    }
  }

  Future<Manga?> _loadEpubManga(File epubFile, {MangaData? dbRecord}) async {
    try {
      final mangaId = MangaId.fromPath(epubFile.path);
      final mangaRecord = dbRecord ?? await MangaDao.getManga(mangaId.value);

      final reader = await ZipReader.open(epubFile);
      String coverPath;
      int pageCount;
      try {
        final entries = reader.readEntries();
        final imageEntries = _resolveEpubImageEntries(reader, entries);
        if (imageEntries.isEmpty) return null;
        pageCount = imageEntries.length;

        coverPath = await _cacheCover(epubFile, reader, imageEntries.first);
      } finally {
        reader.close();
      }

      return _createAndPersistManga(
        mangaId: mangaId,
        path: epubFile.path,
        coverPath: coverPath,
        title: basenameWithoutExtension(epubFile.path),
        pageCount: pageCount,
        size: epubFile.lengthSync(),
        type: 3,
        parentPath: dirname(epubFile.path),
        mangaRecord: mangaRecord,
        modifiedTime: epubFile.statSync().modified,
        shouldUpdate: mangaRecord != null &&
            (mangaRecord.pageCount != pageCount ||
                mangaRecord.coverPath != coverPath),
      );
    } catch (e) {
      LogUtil.e('Failed to load EPUB manga from ${epubFile.path}', error: e);
      return null;
    }
  }

  /// Resolves the image entries from an EPUB's OPF spine order.
  /// Falls back to natural sort of all image files if OPF parsing fails.
  List<ZipEntryMeta> _resolveEpubImageEntries(ZipReader reader, List<ZipEntryMeta> entries) {
    try {
      final containerEntry = entries.where((e) => e.name == 'META-INF/container.xml').firstOrNull;
      if (containerEntry == null) return _fallbackEpubImages(entries);

      final containerXml = XmlDocument.parse(utf8.decode(reader.readEntryContent(containerEntry)));
      final rootfile = containerXml.descendants
          .whereType<XmlElement>()
          .firstWhere((e) => e.name.local == 'rootfile');
      final opfPath = rootfile.getAttribute('full-path')!;

      final opfEntry = entries.where((e) => e.name == opfPath).firstOrNull;
      if (opfEntry == null) return _fallbackEpubImages(entries);

      final opfXml = XmlDocument.parse(utf8.decode(reader.readEntryContent(opfEntry)));
      final manifest = <String, String>{};
      for (final e in opfXml.descendants.whereType<XmlElement>()) {
        if (e.name.local == 'item') {
          manifest[e.getAttribute('id')!] = e.getAttribute('href')!;
        }
      }

      final opfDir = dirname(opfPath);
      final spineImages = <ZipEntryMeta>[];
      for (final e in opfXml.descendants.whereType<XmlElement>()) {
        if (e.name.local != 'itemref') continue;
        final href = manifest[e.getAttribute('idref')];
        if (href == null) continue;
        final fullPath = normalize(join(opfDir, href));
        final entry = reader.findEntry(fullPath);
        if (entry != null && _isImageName(entry.name)) {
          spineImages.add(entry);
        }
      }
      if (spineImages.isNotEmpty) return spineImages;
    } catch (e) {
      LogUtil.d('EPUB OPF spine parse failed, falling back to natural sort', error: e);
    }

    return _fallbackEpubImages(entries);
  }

  List<ZipEntryMeta> _fallbackEpubImages(List<ZipEntryMeta> entries) {
    return entries
        .where((e) => _isImageName(e.name))
        .toList()
      ..sort((a, b) => FileUtil.naturalCompare(a.name, b.name));
  }

  Future<Manga> _createAndPersistManga({
    required MangaId mangaId,
    required String path,
    required String coverPath,
    required String title,
    required int pageCount,
    required int size,
    required int type,
    required String parentPath,
    required MangaData? mangaRecord,
    DateTime? modifiedTime,
    bool shouldUpdate = false,
  }) async {
    final result = Manga(
      id: mangaId,
      path: path,
      cover: LocalImage(path: coverPath),
      title: title,
      lastReadPage: (mangaRecord?.lastReadPage ?? 0).clamp(0, pageCount - 1),
      lastReadTime: mangaRecord?.lastReadTime,
      modifiedTime: modifiedTime,
      groupName: mangaRecord?.groupName ?? Constants.defaultGroupName,
      pageCount: pageCount,
      size: size,
    );

    if (mangaRecord == null) {
      await MangaDao.insertManga(MangaCompanion.insert(
        id: result.id.value,
        title: result.title,
        coverPath: Value(result.cover.path!),
        parentPath: parentPath,
        pageCount: result.pageCount,
        size: result.size,
        sortOrder: 0,
        type: type,
      ));
    } else if (shouldUpdate) {
      await MangaDao.updateManga(MangaCompanion(
        id: Value(result.id.value),
        coverPath: Value(result.cover.path!),
        size: Value(result.size),
        pageCount: Value(result.pageCount),
        lastReadPage: Value(result.lastReadPage),
      ));
    }
    return result;
  }

  List<a.ArchiveFile> _parseEpubImages(a.Archive archive) {
    try {
      final containerEntry = archive.files.firstWhere(
        (f) => f.name == 'META-INF/container.xml',
      );

      final containerXml =
          XmlDocument.parse(utf8.decode(containerEntry.content as List<int>));
      final rootfile = containerXml
          .descendants
          .whereType<XmlElement>()
          .firstWhere((e) => e.name.local == 'rootfile');
      final opfPath = rootfile.getAttribute('full-path')!;

      final opfEntry = archive.files.firstWhere((f) => f.name == opfPath);
      final opfXml =
          XmlDocument.parse(utf8.decode(opfEntry.content as List<int>));

      final manifest = <String, String>{};
      for (final e in opfXml.descendants.whereType<XmlElement>()) {
        if (e.name.local == 'item') {
          manifest[e.getAttribute('id')!] = e.getAttribute('href')!;
        }
      }

      final opfDir = dirname(opfPath);
      final spineImages = <a.ArchiveFile>[];
      for (final e in opfXml.descendants.whereType<XmlElement>()) {
        if (e.name.local != 'itemref') continue;
        final href = manifest[e.getAttribute('idref')];
        if (href == null) continue;
        final fullPath = normalize(join(opfDir, href));
        final entry =
            archive.files.where((f) => f.name == fullPath).firstOrNull;
        if (entry != null && _isImageName(entry.name)) {
          spineImages.add(entry);
        }
      }

      if (spineImages.isNotEmpty) return spineImages;
    } catch (e) {
      LogUtil.d('EPUB spine image parse failed, falling back to natural sort', error: e);
    }

    // Fallback: natural sort of all image files in the archive
    return archive.files
        .where((f) => f.isFile && _isImageName(f.name))
        .toList()
      ..sort((a, b) => FileUtil.naturalCompare(a.name, b.name));
  }

  bool _isImageName(String name) {
    final lower = name.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.bmp') ||
        lower.endsWith('.gif');
  }

  Future<int> _calculateTotalSize(List<File> images) async {
    var total = 0;
    for (final f in images) {
      total += await f.length();
    }
    return total;
  }

  /// Only remove originals after reading back every page of the new ZIP.
  Future<File> _packImages(Directory dir, List<File> files) async {
    final zip = File('${dir.path}.zip');
    await zip.create(exclusive: true);
    try {
      final archive = a.Archive();
      for (final file in files) {
        final bytes = await file.readAsBytes();
        archive.addFile(a.ArchiveFile(basename(file.path), bytes.length, bytes));
      }
      await zip.writeAsBytes(a.ZipEncoder().encode(archive), flush: true);
      final reader = await ZipReader.open(zip);
      try {
        final entries = {for (final e in reader.readEntries()) e.name: e};
        for (final file in files) {
          final entry = entries[basename(file.path)];
          if (entry == null ||
              !listEquals(reader.readEntryContent(entry), await file.readAsBytes())) {
            throw FileSystemException('ZIP verification failed', file.path);
          }
        }
      } finally {
        reader.close();
      }
      return zip;
    } catch (_) {
      await zip.delete();
      rethrow;
    }
  }

  /// Archive mangas in-place: each manga's folder is zipped to
  /// `<mangaPath>.zip`, then the source folder is deleted after verification.
  Future<int> archiveMangasInPlace(
    List<Manga> mangas, {
    void Function(int current, int total)? onProgress,
  }) async {
    var successCount = 0;
    for (var i = 0; i < mangas.length; i++) {
      final manga = mangas[i];
      try {
        final dir = Directory(manga.path);
        if (await File('${dir.path}.zip').exists()) continue;
        final entries = await dir.list(followLinks: false).toList();
        if (entries.isEmpty || entries.any((e) => e is! File || !e.isImageExtension)) {
          continue;
        }
        final files = entries.cast<File>();
        final zipFile = await _packImages(dir, files);
        final zipManga = await _loadZipManga(zipFile);
        if (zipManga == null || zipManga.pageCount != files.length) continue;
        final page = manga.lastReadPage.clamp(0, files.length - 1);
        final migrated =
            await metadataRepo.migrateMetadata(manga.id.value, zipManga.id.value);
        if (migrated is Err<void>) {
          await deleteManga(zipManga, showToast: false);
          throw Exception(migrated.message);
        }
        await MangaDao.updateManga(MangaCompanion(
          id: Value(zipManga.id.value),
          lastReadPage: Value(page),
          lastReadTime: Value(manga.lastReadTime),
          groupName: Value(manga.groupName),
        ));
        await _deleteWithMetadata(manga, () async {
          for (final file in files) {
            await file.delete();
          }
          await dir.delete();
        });
        final attached = await metadataRepo.attachMetadata([zipManga]);
        if (attached is! Ok<List<Manga>>) {
          throw Exception(
            attached.errMessage ?? AppStrings.attachMetadataFailed,
          );
        }
        final attachedZip = attached.value.first;
        final cached = settingPath2Mangas[dir.parent.path];
        cached?.removeWhere((m) => m.id == manga.id || m.id == zipManga.id);
        cached?.add(attachedZip.copyWith(
          lastReadPage: page,
          lastReadTime: manga.lastReadTime,
          groupName: manga.groupName,
        ));
        successCount++;
      } catch (e) {
        LogUtil.e(AppStrings.archiveFail(manga.title), error: e);
      } finally {
        onProgress?.call(i + 1, mangas.length);
      }
    }
    return successCount;
  }

  List<LocalImage> getMangaImages(Manga manga) {
    if (isZipFile(manga.path)) {
      final file = File(manga.path);
      final pages = _archivePages(file, file.readAsBytesSync());
      return [
        for (final page in pages) _extractPageSync(page.file, page.entry),
      ];
    }
    final imageFiles = Directory(manga.path)
        .listSync()
        .whereType<File>()
        .where((f) => f.isImageExtension)
        .toList()
      ..sort(FileUtil.naturalCompareFileOrDir);
    return imageFiles.map((f) => LocalImage(path: f.path)).toList();
  }

  File _cachedImage(Directory cacheDir, String name, {required bool epub}) {
    final normalized = name.replaceAll('\\', '/');
    final path = normalize(join(cacheDir.path, epub ? normalized.replaceAll('/', '_') : normalized));
    if (!isWithin(cacheDir.path, path)) {
      throw const FormatException('Invalid ZIP image path');
    }
    return File(path);
  }

  Iterable<({File file, a.ArchiveFile entry})> _archivePages(
    File file,
    Uint8List bytes,
  ) sync* {
    final cacheDir = _snapshotDir(file, ZipReader.cacheKeyForBytes(bytes));
    final archive = a.ZipDecoder().decodeBytes(bytes);
    final epub = file.path.endsWith('.epub');
    final entries = epub
        ? _parseEpubImages(archive)
        : (archive.files.where((f) => _isImageName(f.name)).toList()
          ..sort((a, b) => FileUtil.naturalCompare(a.name, b.name)));
    for (final entry in entries) {
      yield (file: _cachedImage(cacheDir, entry.name, epub: epub), entry: entry);
    }
  }

  LocalImage _extractPageSync(File file, a.ArchiveFile entry) {
    if (!file.existsSync()) {
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(entry.content);
    }
    return LocalImage(path: file.path, archiveEntryName: entry.name);
  }

  Future<List<LocalImage>> getMangaImagesAsync(Manga manga) async {
    if (isZipFile(manga.path)) {
      final file = File(manga.path);
      final pages = _archivePages(file, await file.readAsBytes());
      final images = <LocalImage>[];
      for (final page in pages) {
        if (!await page.file.exists()) {
          await page.file.parent.create(recursive: true);
          await page.file.writeAsBytes(page.entry.content);
        }
        images.add(LocalImage(path: page.file.path, archiveEntryName: page.entry.name));
      }
      return images;
    }
    final imageFiles = (await Directory(manga.path).list().toList())
        .whereType<File>()
        .where((f) => f.isImageExtension)
        .toList();
    imageFiles.sort(FileUtil.naturalCompareFileOrDir);
    return imageFiles.map((f) => LocalImage(path: f.path)).toList();
  }

  Future<String> _realPath(String path) async {
    var current = normalize(absolute(path));
    final tail = <String>[];
    while (FileSystemEntity.typeSync(current, followLinks: false) ==
        FileSystemEntityType.notFound) {
      final parent = dirname(current);
      if (parent == current) break;
      tail.add(basename(current));
      current = parent;
    }
    try {
      current = normalize(await File(current).resolveSymbolicLinks());
    } catch (_) {}
    for (final part in tail.reversed) {
      current = normalize(join(current, part));
    }
    return current;
  }

  Future<bool> _mergeOutputConflicts(
    List<Manga> mangas,
    Directory output, {
    required bool outputAsZip,
  }) async {
    final outputPath = await _realPath(output.path);
    final zipPath = await _realPath('${output.path}.zip');
    for (final manga in mangas) {
      final source = await _realPath(manga.path);
      if (equals(outputPath, source) || isWithin(source, outputPath)) {
        return true;
      }
      if (outputAsZip && (equals(zipPath, source) || isWithin(source, zipPath))) {
        return true;
      }
    }
    return false;
  }

  Future<Manga?> mergeMangas(
    List<Manga> mangas,
    Directory output, {
    int imageNameStartFrom = 0,
    bool outputAsZip = false,
    void Function(int current, int total)? onProgress,
  }) async {
    // Refuse to reuse an existing non-empty directory: in ZIP mode the
    // intermediate directory is recursively deleted after packing, so merging
    // into a pre-existing folder would destroy its original contents.
    if (await output.exists() && !await output.list().isEmpty) {
      throw Exception(AppStrings.outputDirNotEmpty);
    }
    if (await _mergeOutputConflicts(mangas, output, outputAsZip: outputAsZip)) {
      throw Exception(AppStrings.mergeOutputInsideSource);
    }
    output = await output.create(recursive: true);

    final totalCount = mangas.fold(0, (sum, m) => sum + m.pageCount);
    final digits = totalCount.toString().length;

    onProgress?.call(0, totalCount);

    var createdZip = false;
    try {
      for (final manga in mangas) {
        final imageFiles = await getMangaImagesAsync(manga);
        for (final image in imageFiles) {
          final newName =
              '${imageNameStartFrom.toString().padLeft(digits, '0')}${extension(image.path!)}';
          final target = File(join(output.path, newName));
          await File(image.path!).copy(target.path);
          imageNameStartFrom++;
          onProgress?.call(imageNameStartFrom, totalCount);
        }
      }

      if (outputAsZip) {
        final files = output.listSync().whereType<File>().where((f) => f.isImageExtension).toList()
          ..sort(FileUtil.naturalCompareFileOrDir);
        final zipFile = await _packImages(output, files);
        createdZip = true;
        await output.delete(recursive: true);
        final loaded = await _loadZipManga(zipFile);
        if (loaded == null) throw Exception(AppStrings.mergeFailedEmptyOutput);
        return loaded;
      }

      final loaded = await loadManga(output, attachMetadata: false);
      if (loaded == null) throw Exception(AppStrings.mergeFailedEmptyOutput);
      return loaded;
    } catch (_) {
      // Don't leave a half-written output directory behind on failure.
      if (output.existsSync()) {
        try {
          await output.delete(recursive: true);
        } catch (_) {}
      }
      if (createdZip) {
        final zipFile = File('${output.path}.zip');
        await clearArchiveCache(zipFile.path);
        if (zipFile.existsSync()) {
          try {
            await zipFile.delete();
          } catch (_) {}
        }
      }
      rethrow;
    }
  }

  Future<void> _deleteWithMetadata(
    Manga manga,
    Future<void> Function() removeFiles,
  ) async {
    // Check both database operations before touching the source. A filesystem
    // error must also roll back the row and its author/tag links.
    await appDb.transaction(() async {
      final id = manga.id.value;
      final cleanup = await metadataRepo.deleteMetadata(id);
      if (cleanup is Err<void>) throw StateError(cleanup.message);
      if (await MangaDao.deleteManga(id) != 1) {
        throw StateError(AppStrings.deleteMangaFail(manga.title));
      }
      await removeFiles();
    });
    await clearArchiveCache(manga.path);
  }

  Future<void> deleteManga(Manga manga, {bool showToast = true}) async {
    await _deleteWithMetadata(manga, () async {
      final path = manga.path;
      switch (await FileSystemEntity.type(path)) {
        case FileSystemEntityType.directory:
          await Directory(path).delete(recursive: true);
        case FileSystemEntityType.file:
          await File(path).delete();
        case FileSystemEntityType.notFound:
          break;
        default:
          throw FileSystemException('Unsupported manga file type', path);
      }
    });
    if (showToast) Fluttertoast.showToast(msg: AppStrings.mangaDeleted(manga.title));
  }

  Future<void> deleteMangas(List<Manga> mangas, {bool showToast = true}) async {
    final deleted = <MangaId>{};
    final failures = <MangaId, Object>{};
    for (final manga in mangas) {
      try {
        await deleteManga(manga, showToast: false);
        deleted.add(manga.id);
      } catch (error) {
        failures[manga.id] = error;
      }
    }
    if (failures.isNotEmpty) throw BatchDeleteFailure(deleted, failures);
    if (showToast) Fluttertoast.showToast(msg: AppStrings.deleteSuccess);
  }

  Future<void> deleteImage(LocalImage image) async {
    try {
      await FileUtil.deleteFile(File(image.path!));
      Fluttertoast.showToast(msg: AppStrings.deleteSuccess);
    } catch (e) {
      LogUtil.e(AppStrings.deleteImageFailed, error: e);
      Fluttertoast.showToast(msg: AppStrings.deleteImageFailed);
    }
  }

  /// Deletes a single image entry from a ZIP/CBZ file and clears the temp cache.
  ///
  /// Reads the entire ZIP into memory, removes the entry, and re-encodes it.
  Future<void> deleteImageFromZip(File zipFile, String entryName) async {
    try {
      final bytes = await zipFile.readAsBytes();
      final archive = a.ZipDecoder().decodeBytes(bytes);

      // archive.files may be unmodifiable — filter into a new list
      final toKeep = archive.files.where((f) => f.name != entryName).toList();

      if (toKeep.length == archive.files.length) {
        Fluttertoast.showToast(msg: AppStrings.imageNotFound);
        return;
      }

      archive.clear();
      for (final f in toKeep) {
        archive.addFile(f);
      }

      final newBytes = a.ZipEncoder().encode(archive);
      await zipFile.writeAsBytes(newBytes);

      clearArchiveCacheSync(zipFile.path);

      Fluttertoast.showToast(msg: AppStrings.deleteSuccess);
    } catch (e) {
      LogUtil.e(AppStrings.deleteZipImageFailed, error: e);
      Fluttertoast.showToast(msg: AppStrings.deleteFailed);
      rethrow;
    }
  }
}
