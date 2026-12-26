import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/database/database.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_author.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/models/manga_metadata.dart';
import 'package:manga_reader/service/storage_service.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/ui/widgets/manga_info_sheet.dart';
import 'package:manga_reader/ui/widgets/sheets/tag_edit_sheet.dart';
import 'package:manga_reader/ui/widgets/sheets/tag_picker_sheet.dart';

class _Storage extends StorageService {
  @override
  T? read<T>(String key) => null;

  @override
  Future<void> write(String key, dynamic value) async {}
}

void main() {
  final originalStorage = storageService;
  final originalSetting = metadataSetting;

  setUp(() async {
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    storageService = _Storage();
    metadataSetting = MetadataSetting();
    await metadataSetting.doInit();
  });

  tearDown(() async {
    Get.reset();
    await appDb.close();
    storageService = originalStorage;
    metadataSetting = originalSetting;
  });

  testWidgets('remote details keep passed metadata and skip local lookup', (
    tester,
  ) async {
    await MangaDao.insertManga(MangaCompanion.insert(
      id: 'remote-id',
      parentPath: '/local',
      title: '本地书',
      sortOrder: 0,
      type: 1,
      size: 1,
      pageCount: 3,
    ));
    final repo = MetadataRepositoryImpl();
    await repo.setManualAuthor('remote-id', '本地作者');

    const remote = Manga(
      id: MangaId('remote-id'),
      path: '/remote/book',
      title: '远程书',
      size: 1,
      lastReadPage: 0,
      pageCount: 3,
      groupName: '默认分组',
      cover: LocalImage(path: 'cover.jpg'),
      metadata: MangaMetadata(
        author: MangaAuthor(id: 9, name: '远程作者'),
        parsedTitle: '远程书名',
      ),
    );

    await tester.pumpWidget(GetMaterialApp(
      home: const Scaffold(
        body: MangaInfoSheet(manga: remote, readOnly: true),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('远程作者'), findsOneWidget);
    expect(find.text('本地作者'), findsNothing);
  });

  testWidgets('creating a tag keeps unsaved picker checks', (tester) async {
    await MangaDao.insertManga(MangaCompanion.insert(
      id: 'm1',
      parentPath: '/books',
      title: '书',
      sortOrder: 0,
      type: 1,
      size: 1,
      pageCount: 3,
    ));
    final repo = MetadataRepositoryImpl();
    await repo.createTag('旅行', 0xFF1D9BF0);

    await tester.pumpWidget(GetMaterialApp(
      home: Scaffold(
        body: TextButton(
          onPressed: () => TagPickerSheet.show(['m1']),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('旅行'));
    await tester.pump();
    expect(find.byIcon(Icons.check_box_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(TagEditSheet),
        matching: find.byType(TextField),
      ).first,
      '治愈',
    );
    await tester.tap(find.descendant(
      of: find.byType(TagEditSheet),
      matching: find.text('保存更改'),
    ));
    await tester.pumpAndSettle();

    expect(find.text('旅行'), findsOneWidget);
    expect(find.text('治愈'), findsOneWidget);
    expect(find.byIcon(Icons.check_box_rounded), findsNWidgets(2));
  });
}
