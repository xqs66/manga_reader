part of 'local_manga_service.dart';

extension MangaRename on LocalMangaService {
  Future<File> _journalFile() async =>
      _renameJournal ??
      File(
        join(
          (await getApplicationSupportDirectory()).path,
          'manga-rename.json',
        ),
      );

  Future<Result<RenamedManga>> renameManga(
    Manga manga,
    String name,
    List<LocalImage> images,
  ) async {
    if (_renameInProgress != null || _activeScans != 0) {
      return const Err(AppStrings.renameBusy);
    }
    final title = name.trim();
    final archive = isZipFile(manga.path);
    final suffix = archive ? extension(manga.path) : '';
    final filename = title + suffix;
    if (title.isEmpty ||
        title.endsWith('.') ||
        RegExp(r'[\\/:*?"<>|\x00-\x1f]').hasMatch(title) ||
        RegExp(
          r'^(con|prn|aux|nul|com[1-9]|lpt[1-9])(\.|$)',
          caseSensitive: false,
        ).hasMatch(title) ||
        utf8.encode(filename).length > 255 ||
        (!archive && isZipFile(title.toLowerCase()))) {
      return const Err(AppStrings.invalidMangaName);
    }
    final parent = dirname(manga.path);
    final target = join(parent, filename);
    if (target == manga.path) return Ok((manga: manga, images: images));

    _renameInProgress = Completer<void>();
    try {
      final journal = await _journalFile();
      if (await journal.exists()) {
        return const Err(AppStrings.renameRecoveryFailed);
      }
      final source = archive ? File(manga.path) : Directory(manga.path);
      final type = archive
          ? FileSystemEntityType.file
          : FileSystemEntityType.directory;
      if (manga.id != MangaId.fromPath(manga.path) ||
          await FileSystemEntity.type(manga.path, followLinks: false) != type ||
          await MangaDao.getManga(manga.id.value) == null) {
        return const Err(AppStrings.mangaMissing);
      }
      final newId = MangaId.fromPath(target);
      if (_exists(target) || await MangaDao.getManga(newId.value) != null) {
        return const Err(AppStrings.mangaNameTaken);
      }

      final renamed = await _renameAndMigrate(
        manga,
        source,
        target,
        title,
        newId,
        images,
        journal,
      );
      final list = settingPath2Mangas[parent];
      final index = list?.indexWhere((item) => item.id == manga.id) ?? -1;
      if (index >= 0) list![index] = renamed.manga;
      return Ok(renamed);
    } on _RenameRecoveryFailure catch (e) {
      LogUtil.e(AppStrings.renameRecoveryFailed, error: e);
      return Err(AppStrings.renameRecoveryFailed, e);
    } catch (e) {
      LogUtil.e(AppStrings.renameLocalFailed, error: e);
      return Err(AppStrings.renameLocalFailed, e);
    } finally {
      _renameInProgress!.complete();
      _renameInProgress = null;
    }
  }

  bool _exists(String path) =>
      FileSystemEntity.typeSync(path, followLinks: false) !=
      FileSystemEntityType.notFound;

  Future<RenamedManga> _renameAndMigrate(
    Manga manga,
    FileSystemEntity source,
    String target,
    String title,
    MangaId newId,
    List<LocalImage> images,
    File journal,
  ) async {
    final oldCache = _archiveCacheDir(source.path);
    final newCache = _archiveCacheDir(target);
    FileSystemEntity? moved;
    var movedCache = false;
    late final RenamedManga result;
    try {
      result = await appDb.transaction(() async {
        await MangaDao.changePath(
          oldId: manga.id.value,
          newId: newId.value,
          parentPath: dirname(target),
          title: title,
        );
        await metadataRepo.recognizeRenamedManga(newId.value, title);

        // SQLite cannot roll back a filesystem rename. Persist the intent
        // before moving the book, so startup can undo an interrupted move.
        final temp = File('${journal.path}.tmp');
        await temp.writeAsString(
          jsonEncode({
            'from': source.path,
            'to': target,
            'modified': source.statSync().modified.microsecondsSinceEpoch,
          }),
          flush: true,
        );
        await temp.rename(journal.path);
        if (_exists(target)) throw FileSystemException('Name in use', target);
        moved = source.renameSync(target);

        // Preserve extracted pages, including nested chapter paths, without
        // decompressing the whole archive a second time.
        if (source is File &&
            oldCache.existsSync() &&
            !_exists(newCache.path)) {
          oldCache.renameSync(newCache.path);
          movedCache = true;
        }
        final updated = await loadManga(
          Directory(target),
          attachMetadata: false,
        );
        if (updated == null) throw StateError(AppStrings.loadMangasFailed);
        final attached = (await metadataRepo.attachMetadata([updated])).okValue;
        if (attached == null) throw StateError(AppStrings.attachMetadataFailed);
        final cached = movedCache
            ? await _movedPages(oldCache, newCache, images, updated)
            : null;
        final pages = cached ?? await getMangaImagesAsync(updated);
        if (pages.isEmpty ||
            pages.length != updated.pageCount ||
            (images.isNotEmpty && images.length != pages.length)) {
          throw StateError(AppStrings.loadMangasFailed);
        }
        return (manga: attached.single, images: pages);
      });
    } catch (_) {
      if (moved != null) {
        try {
          if (_exists(source.path)) {
            throw FileSystemException('Cannot restore', source.path);
          }
          moved!.renameSync(source.path);
          if (movedCache && !_exists(oldCache.path)) {
            newCache.renameSync(oldCache.path);
          }
        } on FileSystemException catch (error) {
          throw _RenameRecoveryFailure(error);
        }
      }
      await _discardJournal(journal);
      rethrow;
    }
    await _discardJournal(journal);
    if (source is File && !movedCache) await clearArchiveCache(source.path);
    return result;
  }

  // The OS may have evicted individual pages, or the archive may have been
  // replaced since the reader opened it. In either case extract it again.
  Future<List<LocalImage>?> _movedPages(
    Directory oldCache,
    Directory newCache,
    List<LocalImage> images,
    Manga updated,
  ) async {
    if (images.isEmpty || images.length != updated.pageCount) return null;
    final pages = <LocalImage>[];
    for (final image in images) {
      final path = image.path;
      if (path == null || !isWithin(oldCache.path, path)) return null;
      final movedPath = join(
        newCache.path,
        relative(path, from: oldCache.path),
      );
      if (pages.isEmpty && movedPath != updated.cover.path) return null;
      if (!await File(movedPath).exists()) return null;
      pages.add(
        LocalImage(path: movedPath, archiveEntryName: image.archiveEntryName),
      );
    }
    return pages;
  }

  Future<void> _discardJournal(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (e) {
      LogUtil.e(AppStrings.renameRecoveryFailed, error: e);
    }
  }

  /// Run before scanning: a scan could otherwise register a second copy.
  Future<void> recoverPendingRename() async {
    try {
      final journal = await _journalFile();
      if (!await journal.exists()) return;
      final data =
          jsonDecode(await journal.readAsString()) as Map<String, dynamic>;
      final from = data['from'] as String;
      final to = data['to'] as String;
      final oldRecord = await MangaDao.getManga(MangaId.fromPath(from).value);
      final newRecord = await MangaDao.getManga(MangaId.fromPath(to).value);
      if (oldRecord != null && newRecord == null && !_exists(from)) {
        final target = isZipFile(from) ? File(to) : Directory(to);
        if (dirname(from) != dirname(to) ||
            oldRecord.parentPath != dirname(from) ||
            target.statSync().modified.microsecondsSinceEpoch !=
                data['modified'] ||
            !target.existsSync() ||
            FileSystemEntity.isLinkSync(to)) {
          throw StateError(AppStrings.renameRecoveryFailed);
        }
        target.renameSync(from);
      }
      await _discardJournal(journal);
    } catch (e) {
      LogUtil.e(AppStrings.renameRecoveryFailed, error: e);
    }
  }
}

class _RenameRecoveryFailure implements Exception {
  final FileSystemException cause;
  const _RenameRecoveryFailure(this.cause);

  @override
  String toString() => cause.toString();
}
