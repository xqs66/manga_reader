import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/constants.dart';
import 'package:manga_reader/core/enums/sort_mode.dart';
import 'package:manga_reader/core/repository/manga_repository.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/models/read_info.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/service/lan_server_service.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:manga_reader/service/storage_service.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:manga_reader/ui/pages/lan/lan_server/lan_server_page_controller.dart';
import 'package:manga_reader/ui/pages/mangas/mangas_page_controller.dart';
import 'package:manga_reader/ui/pages/reader/reader_page.dart';
import 'package:manga_reader/ui/pages/reader/reader_page_controller.dart';

class _RunningServer extends Fake implements LanServerService {
  @override
  bool get isRunning => true;
  @override
  String get address => '192.168.1.2:9090';
  @override
  String get token => '123456';
  @override
  int get port => 9090;
}

class _Storage extends StorageService {
  final values = <String, dynamic>{};

  @override
  T? read<T>(String key) => values[key] as T?;

  @override
  Future<void> write(String key, dynamic value) async {
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

class _Repository extends Fake implements MangaRepository {
  final savedPages = <int>[];
  late final remote = Completer<Result<List<Manga>>>();

  @override
  Future<Result<List<GroupInfo>>> fetchGroups(String parentPath) async =>
      const Ok([GroupInfo(name: 'group', isExpanded: true)]);

  @override
  Future<Result<List<Manga>>> loadMangasInDir(Directory dir) => remote.future;

  @override
  Future<List<LocalImage>> getMangaImagesAsync(Manga manga) async =>
      List.generate(manga.pageCount, (i) => LocalImage(path: 'page$i.png'));

  @override
  Future<Result<void>> addGroup(String name, String parentPath) async =>
      const Ok(null);

  @override
  Future<Result<void>> removeGroup(String name, String parentPath) async =>
      const Ok(null);

  @override
  Future<Result<void>> moveMangasToGroup(
    Set<MangaId> ids,
    String group,
  ) async => const Ok(null);

  @override
  Future<void> updateMangaReadProgress(MangaId id, int lastReadPage) async {
    savedPages.add(lastReadPage);
  }
}

Manga _book(String title, int pages, int year) => Manga(
  id: MangaId(title),
  title: title,
  path: 'shelf/$title',
  pageCount: pages,
  size: 1,
  lastReadPage: 0,
  lastReadTime: DateTime(year),
  modifiedTime: DateTime(year),
  groupName: 'group',
  cover: LocalImage(path: 'cover.jpg'),
);

void main() {
  final originalStorage = storageService;
  final originalSettings = readSetting;
  final originalService = localMangaService;
  late _Repository repo;
  late _Storage storage;
  List<Manga> scanned() => [_book('2', 20, 2020), _book('10', 10, 2024)];

  setUp(() async {
    storageService = storage = _Storage();
    readSetting = ReadSetting();
    await readSetting.doInit();
    localMangaService = LocalMangaService();
    localMangaService.settingPath2Mangas['shelf'] = scanned();
    repo = _Repository();
    Get.put<MangaRepository>(repo);
  });

  tearDown(() {
    Get.reset();
    storageService = originalStorage;
    readSetting = originalSettings;
    localMangaService = originalService;
  });

  testWidgets('reopening a running server restores the QR code URL', (
    tester,
  ) async {
    final original = lanServerService;
    addTearDown(() => lanServerService = original);
    lanServerService = _RunningServer();
    final page = Get.put(LanServerPageController());
    expect(
      page.state.connectionUrl,
      'mangareader://connect?host=192.168.1.2&port=9090&token=123456',
    );
  });

  for (final mode in [
    SortMode.pageCount,
    SortMode.lastRead,
    SortMode.modifiedTime,
    SortMode.title,
  ]) {
    testWidgets('restores $mode and direction on a freshly scanned shelf', (
      tester,
    ) async {
      final first = Get.put(MangasPageController());
      await first.enterMangaDir('shelf');
      first.enterGridGroup('group');
      first.handleSort(mode);
      expect(first.state.mangas.first.title, '10');
      final ascending = first.state.sortAscending;
      await tester.pump();
      Get.delete<MangasPageController>();
      localMangaService.settingPath2Mangas['shelf'] = scanned();
      final restored = Get.put(MangasPageController());
      await tester.pumpWidget(const SizedBox());
      expect(restored.state.sortMode, mode);
      expect(restored.state.sortAscending, ascending);
      expect(restored.state.currentGridGroup, 'group');
      expect(restored.mangasForCurrentGrid.first.title, '10');
      restored.handleSort(mode);
      expect(restored.mangasForCurrentGrid.first.title, '2');
    });
  }

  testWidgets('a removed source is not restored or put back into the cache', (
    tester,
  ) async {
    storage.values.addAll({
      'last_source_path': 'gone',
      'last_group_name': 'group',
    });
    final shelf = Get.put(MangasPageController());
    await tester.pumpWidget(const SizedBox());
    expect(shelf.state.isAtRoot, isTrue);
    expect(storage.values, isEmpty);
    await shelf.enterMangaDir('shelf');
    shelf.enterGridGroup('group');
    localMangaService.settingPath2Mangas.clear();
    await shelf.handlePopNext();
    expect(shelf.state.isAtRoot, isTrue);
    expect(localMangaService.settingPath2Mangas, isEmpty);
    expect(storage.values, isEmpty);
  });

  testWidgets('a late server response cannot overwrite a local shelf', (
    tester,
  ) async {
    final shelf = Get.put(MangasPageController());
    await tester.pump();
    final pending = shelf.enterMangaDir('remote', repo: repo);
    shelf.backToRoot();
    await shelf.enterMangaDir('shelf');
    repo.remote.complete(Ok([_book('remote', 3, 2026)]));
    await pending;
    expect(shelf.state.mangas.first.title, '2');
    expect(storage.values['last_source_path'], 'shelf');
  });

  testWidgets(
    'random sort is restored and stays stable when returning from a book',
    (tester) async {
      storage.values.addAll({
        'last_source_path': 'shelf',
        'sort_mode': SortMode.random.index,
      });
      final shelf = Get.put(MangasPageController());
      await tester.pumpWidget(const SizedBox());
      expect(shelf.state.sortMode, SortMode.random);
      final order = shelf.state.mangas.toList();
      await shelf.handlePopNext();
      expect(shelf.state.mangas, order);
    },
  );

  testWidgets(
    'rename and deletion keep the active group and saved path in sync',
    (tester) async {
      final shelf = Get.put(MangasPageController());
      await shelf.enterMangaDir('shelf');
      expect(shelf.state.groups, contains(Constants.defaultGroupName));
      shelf.enterGridGroup('group');
      await shelf.handleRenameGroup('group', 'new');
      expect(shelf.state.currentGridGroup, 'new');
      expect(storage.values['last_group_name'], 'new');
      expect(shelf.mangasForCurrentGrid, hasLength(2));
      shelf.state.toDefaultGroupOnceDelete = true;
      await shelf.handleDeleteGroupInPath('new', 'shelf');
      expect(shelf.state.currentGridGroup, isNull);
      expect(storage.values['last_group_name'], isNull);
      expect(
        shelf.state.mangas.every(
          (m) => m.groupName == Constants.defaultGroupName,
        ),
        isTrue,
      );
    },
  );

  testWidgets('switching layouts keeps the current spread and page', (
    tester,
  ) async {
    readSetting.readingMode.value = ReadingMode.singleLTR;
    await tester.pumpWidget(
      GetMaterialApp(
        home: const Scaffold(),
        getPages: [GetPage(name: '/reader', page: () => const ReaderPage())],
      ),
    );
    Get.toNamed(
      '/reader',
      arguments: ReadInfo(mangaInfo: scanned().first, pageCount: 20),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final reader = Get.find<ReaderPageController>();
    reader.handleJumpToPage(4);
    await tester.pump();
    expect(reader.state.currentIndex, 4);
    await readSetting.saveReadingMode(ReadingMode.singleLTRDouble);
    await tester.pump();
    expect(reader.pageIndicator, '4-5/20');
    expect(reader.state.pageController.page, 2);
    await tester.pump(const Duration(milliseconds: 300));
    reader.toggleMenuOpen();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.navigate_next_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(reader.pageIndicator, '6-7/20');
    await readSetting.saveReadingMode(ReadingMode.strip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(reader.state.currentIndex, 5);
    await readSetting.saveReadingMode(ReadingMode.singleLTR);
    await tester.pump();
    expect(reader.state.pageController.page, 5);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(repo.savedPages.last, 5);
  });

  for (final systemBack in [true, false]) {
    testWidgets(
      'reader restores both bars on ${systemBack ? "system" : "toolbar"} back',
      (tester) async {
        final calls = <MethodCall>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method.startsWith('SystemChrome.setEnabled')) {
              calls.add(call);
            }
            return null;
          },
        );
        readSetting.readingMode.value = ReadingMode.singleLTR;
        await tester.pumpWidget(
          GetMaterialApp(
            home: const Scaffold(body: Text('shelf')),
            getPages: [
              GetPage(name: '/reader', page: () => const ReaderPage()),
            ],
          ),
        );
        Get.toNamed(
          '/reader',
          arguments: ReadInfo(
            mangaInfo: scanned().first,
            pageCount: 20,
            lastReadIndex: 27,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        final reader = Get.find<ReaderPageController>();
        expect(reader.state.currentIndex, 19);
        expect(calls.last.arguments, 'SystemUiMode.immersiveSticky');
        if (systemBack) {
          await tester.binding.handlePopRoute();
        } else {
          await readSetting.saveEnableImmersiveMode(false);
          expect(calls[calls.length - 2].arguments, [
            'SystemUiOverlay.top',
            'SystemUiOverlay.bottom',
          ]);
          await readSetting.saveEnableImmersiveMode(true);
          reader.toggleMenuOpen();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          await tester.tap(find.byType(BackButton));
        }
        await tester.pumpAndSettle();
        expect(find.text('shelf'), findsOneWidget);
        expect(calls[calls.length - 2].arguments, [
          'SystemUiOverlay.top',
          'SystemUiOverlay.bottom',
        ]);
        expect(calls.last.arguments, 'SystemUiMode.edgeToEdge');
        expect(repo.savedPages, [19]);
      },
    );
  }
}
