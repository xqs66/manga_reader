import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/manga_filter.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/settings/path_setting.dart';
import 'package:manga_reader/ui/pages/home/home_page_controller.dart';
import 'package:manga_reader/ui/pages/mangas/mangas_page.dart';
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
import 'package:manga_reader/ui/widgets/app_icon.dart';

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
  final savedIds = <MangaId>[];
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
  Future<Result<RenamedManga>> renameManga(
    Manga manga, String name, List<LocalImage> images,
  ) async => Ok((
    manga: manga.copyWith(id: MangaId(name), title: name, path: 'shelf/$name'),
    images: [for (final image in images) LocalImage(path: '$name/${image.path}')],
  ));

  @override
  Future<void> updateMangaReadProgress(MangaId id, int lastReadPage) async {
    savedIds.add(id);
    savedPages.add(lastReadPage);
  }

  @override
  bool hasCachedDirectory(String path) =>
      localMangaService.settingPath2Mangas.containsKey(path);

  @override
  List<Manga> cachedMangas(String path) =>
      localMangaService.settingPath2Mangas[path] ?? [];

  @override
  void replaceCachedMangas(String path, List<Manga> mangas) {
    localMangaService.settingPath2Mangas[path] = mangas;
  }

  @override
  void shuffleCachedMangas(String path) {
    localMangaService.settingPath2Mangas[path]?.shuffle();
  }

  @override
  int cachedMangaCount(String path) =>
      localMangaService.settingPath2Mangas[path]?.length ?? 0;

  @override
  Future<Result<void>> refreshMangasInDir(Directory dir) async =>
      const Ok(null);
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
  final originalPaths = pathSetting;
  final originalSettings = readSetting;
  final originalService = localMangaService;
  late _Repository repo;
  late _Storage storage;
  List<Manga> scanned() => [_book('2', 20, 2020), _book('10', 10, 2024)];

  setUp(() async {
    storageService = storage = _Storage();
    pathSetting = PathSetting();
    await pathSetting.doInit();
    readSetting = ReadSetting();
    await readSetting.doInit();
    localMangaService = LocalMangaService();
    localMangaService.settingPath2Mangas['shelf'] = scanned();
    repo = _Repository();
    Get.put<MangaRepository>(repo);
  });

  tearDown(() {
    Get.reset();
    pathSetting = originalPaths;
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
    expect(shelf.state.currentPath, isNull);
    expect(storage.values, isEmpty);
    await shelf.enterMangaDir('shelf');
    shelf.enterGridGroup('group');
    localMangaService.settingPath2Mangas.clear();
    await shelf.handlePopNext();
    expect(shelf.state.currentPath, isNull);
    expect(localMangaService.settingPath2Mangas, isEmpty);
    expect(storage.values, isEmpty);
  });

  testWidgets(
    'the first directory opens automatically and removed sources fall back',
    (tester) async {
      final shelf = Get.put(MangasPageController());
      await tester.pumpWidget(const SizedBox());
      pathSetting.paths.add('shelf');
      await tester.pumpAndSettle();
      expect(shelf.state.currentPath, 'shelf');
      expect(shelf.visibleMangas, hasLength(2));
      localMangaService.settingPath2Mangas['second'] = [];
      pathSetting.paths.add('second');
      await tester.pumpAndSettle();
      expect(shelf.state.currentPath, 'shelf');
      shelf.enterGridGroup('group');
      pathSetting.removePath('shelf');
      await tester.pumpAndSettle();
      expect(shelf.state.currentPath, 'second');
      expect(storage.values['last_source_path'], 'second');
      expect(storage.values['last_group_name'], isNull);
      pathSetting.removePath('second');
      await tester.pumpAndSettle();
      expect(shelf.state.currentPath, isNull);
      expect(storage.values['last_source_path'], isNull);
    },
  );

  testWidgets('switching clears filters, selection and pending searches', (
    tester,
  ) async {
    final home = Get.put(HomePageController());
    final shelf = Get.put(MangasPageController());
    await shelf.enterMangaDir('shelf');
    shelf.enterGridGroup('group');
    shelf.applyFilter(const MangaFilter(unidentifiedAuthor: true));
    shelf.handleLongPressManga(shelf.visibleMangas.first);
    shelf.toggleSearchMode();
    shelf.state.searchTextController.text = '10';
    shelf.handleSearch();
    localMangaService.settingPath2Mangas['second'] = [_book('other', 3, 2026)];
    await shelf.enterMangaDir('second');
    await tester.pump(const Duration(milliseconds: 500));
    expect(shelf.state.filter.isEmpty, isTrue);
    expect(shelf.state.selectedMangaIds, isEmpty);
    expect(shelf.state.searchedMangas, isEmpty);
    expect(shelf.state.searchTextController.text, isEmpty);
    expect(shelf.canPopShelf, isTrue);
    expect(home.state.showBottomBar, isTrue);
    expect(shelf.visibleMangas.single.title, 'other');
  });

  testWidgets(
    'switching directories keeps a single shelf and consistent back behavior',
    (tester) async {
      storage.values['lan_saved_servers'] = [
        <String, dynamic>{'host': 'localhost', 'port': 9000},
      ];
      localMangaService.settingPath2Mangas.addAll({'first': [], 'second': []});
      pathSetting.paths.addAll(['first', 'second']);
      await tester.pumpWidget(GetMaterialApp(home: MangasPage()));
      await tester.pumpAndSettle();
      final shelf = Get.find<MangasPageController>();
      expect(shelf.state.currentPath, 'first');
      expect(find.text(AppStrings.category), findsOneWidget);
      expect(find.text('second'), findsNothing);
      final folder = find.byWidgetPredicate(
        (widget) => widget is AppIcon && widget.icon == AppIcons.folder,
      );
      expect(find.byTooltip(AppStrings.switchDirectory), findsOneWidget);
      await tester.tap(folder);
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.lanBookshelf));
      await tester.pumpAndSettle();
      expect(find.text('localhost:9000'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(shelf.state.currentPath, 'first');
      await tester.tap(find.text('first'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('second').first);
      await tester.pumpAndSettle();
      expect(shelf.state.currentPath, 'second');
      expect(find.text(AppStrings.category), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      shelf.enterGridGroup('group');
      shelf.toggleSearchMode();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(shelf.state.isSearchMode, isFalse);
      expect(shelf.state.currentGridGroup, 'group');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(shelf.state.currentGridGroup, isNull);
      expect(shelf.state.currentPath, 'second');
      pathSetting.removePath('first');
      await tester.pumpAndSettle();
      expect(find.byTooltip(AppStrings.switchDirectory), findsNothing);
      expect(folder, findsNothing);
      expect(find.text(AppStrings.bookshelf), findsOneWidget);
      expect(find.text(AppStrings.category), findsOneWidget);
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.lanBookshelf));
      await tester.pumpAndSettle();
      expect(find.text('localhost:9000'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      pathSetting.removePath('second');
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.addPath), findsOneWidget);
      expect(find.text(AppStrings.lanBookshelf), findsOneWidget);
      await tester.tap(find.text(AppStrings.lanBookshelf));
      await tester.pumpAndSettle();
      expect(find.text('localhost:9000'), findsOneWidget);
    },
  );

  testWidgets('remote browsing keeps local sort and group preferences', (
    tester,
  ) async {
    final shelf = Get.put(MangasPageController());
    await shelf.enterMangaDir('shelf');
    shelf.enterGridGroup('group');
    shelf.handleSort(SortMode.pageCount);
    final saved = Map.of(storage.values);
    repo.remote.complete(
      Ok([_book('remote', 3, 2026).copyWith(groupName: 'remote group')]),
    );
    final remote = Get.put(
      MangasPageController(repo: repo, remotePath: 'remote'),
      tag: 'remote',
    );
    await tester.pumpWidget(const SizedBox());
    remote.enterGridGroup('remote group');
    remote.handleSort(SortMode.title);
    expect(remote.visibleMangas.single.title, 'remote');
    remote.handleShelfBack();
    expect(remote.state.currentGridGroup, isNull);
    expect(shelf.state.currentGridGroup, 'group');
    expect(shelf.state.sortMode, SortMode.pageCount);
    expect(storage.values, saved);
  });

  testWidgets(
    'a LAN route and late responses leave the local directory intact',
    (tester) async {
      localMangaService.settingPath2Mangas['first'] = [];
      pathSetting.paths.add('first');
      await tester.pumpWidget(
        GetMaterialApp(home: MangasPage(), getPages: Routes.pages),
      );
      await tester.pumpAndSettle();
      final shelf = Get.find<MangasPageController>();
      shelf.enterGridGroup('group');
      shelf.applyFilter(const MangaFilter(unidentifiedAuthor: true));
      Get.toNamed(Routes.lanBookshelf, arguments: (path: 'remote', repo: repo));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final remote = tester
          .widget<MangasPage>(find.byType(MangasPage))
          .controller;
      expect(remote.state.isRemotePath, isTrue);
      expect(remote.state.currentPath, 'remote');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      repo.remote.complete(Ok([_book('remote', 3, 2026)]));
      await tester.pump();
      expect(remote.isClosed, isTrue);
      expect(shelf.state.currentPath, 'first');
      expect(shelf.state.mangas, isEmpty);
      expect(shelf.state.filter.unidentifiedAuthor, isTrue);
      expect(storage.values['last_source_path'], 'first');
      expect(storage.values['last_group_name'], 'group');
    },
  );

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

  testWidgets('renaming while reading keeps the page and saves to the new ID', (tester) async {
    readSetting.readingMode.value = ReadingMode.singleLTR;
    await tester.pumpWidget(
      GetMaterialApp(
        home: const Scaffold(),
        getPages: [GetPage(name: '/reader', page: () => const ReaderPage())],
      ),
    );
    final book = scanned().first;
    Get.toNamed('/reader', arguments: ReadInfo(mangaInfo: book, pageCount: 20));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final reader = Get.find<ReaderPageController>();
    reader.handleJumpToPage(4);
    await tester.pump();
    expect((await reader.renameManga('new')).isOk, isTrue);
    await tester.pump();
    expect(repo.savedIds.last, book.id);
    expect(repo.savedPages.last, 4);
    expect(reader.state.currentIndex, 4);
    expect(reader.state.pageController.page, 4);
    expect(reader.state.readInfo.images[4].path, 'new/page4.png');
    reader.handleJumpToPage(6);
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(repo.savedIds.last, const MangaId('new'));
    expect(repo.savedPages.last, 6);
  });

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
