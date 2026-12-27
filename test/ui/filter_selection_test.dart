import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/repository/manga_repository.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_author.dart';
import 'package:manga_reader/models/manga_filter.dart';
import 'package:manga_reader/ui/widgets/sheets/filter_sheet.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/models/manga_metadata.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:manga_reader/service/storage_service.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:manga_reader/ui/pages/home/home_page_controller.dart';
import 'package:manga_reader/ui/pages/mangas/mangas_page_controller.dart';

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

Manga _book(String id, {List<MangaTag> tags = const []}) {
  return Manga(
    id: MangaId(id),
    path: 'shelf/$id',
    title: id,
    size: 1,
    lastReadPage: 0,
    pageCount: 1,
    groupName: 'group',
    cover: const LocalImage(path: 'cover.jpg'),
    metadata: MangaMetadata(tags: tags),
  );
}

void main() {
  final originalStorage = storageService;
  final originalSettings = readSetting;
  final originalService = localMangaService;
  const travel = MangaTag(id: 1, name: '旅行', color: 0xFF1D9BF0);
  const heal = MangaTag(id: 2, name: '治愈', color: 0xFFE85D75);
  late _FakeRepo fake;

  setUp(() async {
    storageService = _Storage();
    readSetting = ReadSetting();
    await readSetting.doInit();
    localMangaService = LocalMangaService();
    localMangaService.settingPath2Mangas['shelf'] = [
      _book('a', tags: [travel]),
      _book('b', tags: [heal]),
    ];
    fake = _FakeRepo();
    Get.put<MangaRepository>(fake);
  });

  tearDown(() {
    Get.reset();
    storageService = originalStorage;
    readSetting = originalSettings;
    localMangaService = originalService;
  });

  test('card lookups follow replacements, reordering and removals', () {
    final shelf = MangasPageController(repo: fake);
    final a = _book('a');
    final b = _book('b');
    shelf.state.mangas = [a, b];
    expect(shelf.currentManga(b), same(b));
    final updated = _book('b');
    shelf.state.mangas[1] = updated;
    expect(shelf.currentManga(b), same(updated));
    shelf.state.mangas = [updated, a];
    expect(shelf.currentManga(b), same(updated));
    shelf.state.mangas.removeAt(0);
    expect(shelf.currentManga(a), same(a));
    expect(shelf.currentManga(b), same(b));
  });

  testWidgets('filter choices come from the active group only', (tester) async {
    final books = [
      _book('a').copyWith(
        metadata: const MangaMetadata(
          author: MangaAuthor(id: 1, name: 'Alice'),
          tags: [travel],
        ),
      ),
      _book('b').copyWith(
        groupName: 'other',
        metadata: const MangaMetadata(
          author: MangaAuthor(id: 2, name: 'Bob'),
          tags: [heal],
        ),
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FilterSheet(
            mangas: books,
            groupName: 'group',
            initial: const MangaFilter(),
            onApply: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsNothing);
    expect(find.text(travel.name), findsOneWidget);
    expect(find.text(heal.name), findsNothing);
  });

  testWidgets('filter and search start from the visible shelf', (tester) async {
    final shelf = Get.put(MangasPageController());
    await shelf.enterMangaDir('shelf');
    shelf.state.isSelectMode = true;
    shelf.state.selectedMangaIds.addAll([
      const MangaId('a'),
      const MangaId('b'),
    ]);
    shelf.applyFilter(const MangaFilter(tagIds: {1}));
    expect(shelf.visibleMangas.map((e) => e.id.value), ['a']);
    expect(shelf.state.selectedMangaIds, {const MangaId('a')});

    shelf.toggleSearchMode();
    expect(shelf.state.searchedMangas.map((e) => e.id.value), ['a']);
  });

  testWidgets('merge keeps the order mangas were selected', (tester) async {
    localMangaService.settingPath2Mangas['shelf'] = [
      _book('a', tags: [travel]),
      _book('b', tags: [travel]),
    ];
    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: SizedBox())),
    );
    Get.put(HomePageController());
    final shelf = Get.put(MangasPageController(repo: fake));
    await shelf.enterMangaDir('shelf');
    shelf.state.isSelectMode = true;
    shelf.handleSelectManga(
      shelf.state.mangas.firstWhere((m) => m.title == 'b'),
    );
    shelf.handleSelectManga(
      shelf.state.mangas.firstWhere((m) => m.title == 'a'),
    );
    expect(shelf.state.selectedMangas.map((e) => e.title), ['b', 'a']);
    shelf.applyFilter(const MangaFilter(tagIds: {1}));
    expect(shelf.state.selectedMangas.map((e) => e.title), ['b', 'a']);

    Get.dialog(const SizedBox.shrink());
    await tester.pump();
    shelf.mergeNameController.text = '合集';
    final pending = shelf.handleMergeSelected();
    await tester.pump();
    await pending;
    await tester.pump();
    expect(fake.merged?.map((e) => e.title), ['b', 'a']);
  });

  test('merge dialog can fill the common prefix of selected titles', () async {
    localMangaService.settingPath2Mangas['shelf'] = [
      _book('abcabc'),
      _book('abbbbb'),
    ];
    Get.put(HomePageController());
    final shelf = Get.put(MangasPageController(repo: fake));
    await shelf.enterMangaDir('shelf');
    shelf.state.isSelectMode = true;
    shelf.handleSelectManga(shelf.state.mangas[0]);
    shelf.handleSelectManga(shelf.state.mangas[1]);
    shelf.handleFillMergeCommonPrefix();
    expect(shelf.mergeNameController.text, 'ab');
  });
}

class _FakeRepo extends Fake implements MangaRepository {
  List<Manga>? merged;

  @override
  Future<Result<List<GroupInfo>>> fetchGroups(String parentPath) async =>
      const Ok([GroupInfo(name: '默认分组', isExpanded: true)]);

  @override
  Future<Result<void>> addGroup(String name, String parentPath) async =>
      const Ok(null);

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
  Future<Result<Manga>> mergeMangas(
    List<Manga> mangas,
    Directory output, {
    int imageNameStartFrom = 0,
    bool outputAsZip = false,
    void Function(int current, int total)? onProgress,
  }) async {
    merged = List<Manga>.from(mangas);
    return const Err('stop');
  }
}
