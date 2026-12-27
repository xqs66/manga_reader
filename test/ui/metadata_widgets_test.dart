import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/database/dao/manga_dao.dart';
import 'package:manga_reader/database/database.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_author.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/models/manga_metadata.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/service/storage_service.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/ui/widgets/manga_info_sheet.dart';
import 'package:manga_reader/ui/widgets/manga_info_tags.dart';
import 'package:manga_reader/ui/widgets/sheets/author_edit_sheet.dart';
import 'package:manga_reader/ui/widgets/sheets/tag_edit_sheet.dart';
import 'package:manga_reader/ui/widgets/sheets/tag_picker_sheet.dart';
import 'package:manga_reader/ui/widgets/tag_chip.dart';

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
    await MangaDao.insertManga(
      MangaCompanion.insert(
        id: 'remote-id',
        parentPath: '/local',
        title: '本地书',
        sortOrder: 0,
        type: 1,
        size: 1,
        pageCount: 3,
      ),
    );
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

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: MangaInfoSheet(
            manga: remote,
            readOnly: true,
            onRename: (_) async => fail('Remote books cannot be renamed'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('远程作者'), findsOneWidget);
    expect(find.text('本地作者'), findsNothing);
    expect(find.byTooltip(AppStrings.copy), findsOneWidget);
    expect(find.byTooltip(AppStrings.renameManga), findsNothing);
    expect(find.text(AppStrings.tags), findsOneWidget);
    expect(find.text(AppStrings.noTagsYet), findsOneWidget);
    expect(find.text(AppStrings.edit), findsNothing);
  });

  testWidgets(
    'local details lock the suffix and allow retry after a conflict',
    (tester) async {
      const book = Manga(
        id: MangaId('book'),
        path: '/books/旧书.cbz',
        title: '旧书',
        size: 1,
        lastReadPage: 0,
        pageCount: 3,
        groupName: '默认分组',
        cover: LocalImage(path: 'cover.jpg'),
      );
      final attempts = <String>[];
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: MangaInfoSheet(
              manga: book,
              onRename: (name) async {
                attempts.add(name);
                if (name == '冲突') return const Err(AppStrings.mangaNameTaken);
                return Ok(
                  book.copyWith(
                    id: MangaId(name),
                    title: name,
                    path: '/books/$name.cbz',
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.tags), findsOneWidget);
      expect(find.text(AppStrings.noTagsYet), findsOneWidget);
      expect(find.text(AppStrings.edit), findsOneWidget);
      final sheetRect = tester.getRect(find.byType(MangaInfoSheet));
      final copyRect = tester.getRect(find.byTooltip(AppStrings.copy));
      final editRect = tester.getRect(find.byTooltip(AppStrings.renameManga));
      expect(copyRect.right, closeTo(sheetRect.right - 20, 1));
      expect(copyRect.left - editRect.right, closeTo(8, 0.5));
      expect(
        editRect.height,
        lessThan(tester.getRect(find.text(AppStrings.type)).height + 24),
      );
      await tester.tap(find.byTooltip(AppStrings.renameManga));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, '旧书');
      expect(find.text('.cbz'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        '第一行标题很长需要换行显示内容\n第二行\n第三行',
      );
      await tester.pump();
      final suffixRect = tester.getRect(find.text('.cbz'));
      final fieldRect = tester.getRect(find.byType(TextField));
      expect(fieldRect.height, greaterThan(suffixRect.height * 2));
      expect(suffixRect.bottom, closeTo(fieldRect.bottom, 2));
      await tester.enterText(find.byType(TextField), '旧书');
      await tester.pump();
      expect(
        tester
            .widget<TextButton>(
              find.widgetWithText(TextButton, AppStrings.confirm),
            )
            .onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextField), '冲突');
      await tester.pump();
      await tester.tap(find.text(AppStrings.confirm));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.mangaNameTaken), findsOneWidget);
      await tester.enterText(find.byType(TextField), ' 新书 ');
      await tester.pump();
      await tester.tap(find.text(AppStrings.confirm));
      await tester.pumpAndSettle();
      expect(attempts, ['冲突', '新书']);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('新书'), findsNWidgets(2));
      expect(find.text('旧书'), findsNothing);
    },
  );

  testWidgets('info tags stay within two lines and open the picker from edit', (
    tester,
  ) async {
    final tags = [
      for (var i = 0; i < 20; i++)
        MangaTag(id: i, name: '很长的标签名称$i', color: 0xFF1D9BF0),
    ];
    final book = Manga(
      id: const MangaId('tagged'),
      path: '/books/标签书',
      title: '标签书',
      size: 1,
      lastReadPage: 0,
      pageCount: 3,
      groupName: '默认分组',
      cover: const LocalImage(path: 'cover.jpg'),
      metadata: MangaMetadata(tags: tags),
    );
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              height: 720,
              child: MangaInfoSheet(manga: book, readOnly: true),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final strip = tester.getRect(find.byType(MangaInfoTags));
    expect(strip.height, lessThanOrEqualTo(TagChip.defaultHeight * 2 + 6));
    expect(find.text('很长的标签名称0'), findsOneWidget);
    expect(find.text('很长的标签名称19'), findsNothing);
    expect(find.textContaining('+'), findsOneWidget);
    expect(
      tester.getRect(find.text(AppStrings.tags)).top,
      closeTo(strip.top + 4, 8),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              height: 720,
              child: MangaInfoSheet(manga: book),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.edit));
    await tester.pumpAndSettle();
    expect(find.byType(TagPickerSheet), findsOneWidget);
  });

  testWidgets('info tag chips report the same tap as list tags', (
    tester,
  ) async {
    MangaTag? tapped;
    final tags = [
      const MangaTag(id: 3, name: '日常', color: 0xFF1D9BF0),
      const MangaTag(id: 8, name: '校园', color: 0xFF0F9D58),
    ];
    final book = Manga(
      id: const MangaId('tagged-tap'),
      path: '/books/标签书',
      title: '标签书',
      size: 1,
      lastReadPage: 0,
      pageCount: 3,
      groupName: '默认分组',
      cover: const LocalImage(path: 'cover.jpg'),
      metadata: MangaMetadata(tags: tags),
    );
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              height: 720,
              child: MangaInfoSheet(
                manga: book,
                readOnly: true,
                onTagTap: (tag) => tapped = tag,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('日常'));
    expect(tapped?.id, 3);
    await tester.tap(find.text('校园'));
    expect(tapped?.id, 8);
  });

  testWidgets('creating a tag keeps unsaved picker checks', (tester) async {
    await MangaDao.insertManga(
      MangaCompanion.insert(
        id: 'm1',
        parentPath: '/books',
        title: '书',
        sortOrder: 0,
        type: 1,
        size: 1,
        pageCount: 3,
      ),
    );
    final repo = MetadataRepositoryImpl();
    await repo.createTag('旅行', 0xFF1D9BF0);

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: TextButton(
            onPressed: () => TagPickerSheet.show(['m1']),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final row = tester.getRect(
      find.ancestor(of: find.text('旅行'), matching: find.byType(InkWell)),
    );
    await tester.tapAt(Offset(row.right - 8, row.center.dy));
    await tester.pump();
    expect(find.byIcon(Icons.check_box_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(TagEditSheet),
            matching: find.byType(TextField),
          )
          .first,
      '治愈',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(TagEditSheet),
        matching: find.text('保存更改'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('旅行'), findsOneWidget);
    expect(find.text('治愈'), findsOneWidget);
    expect(find.byIcon(Icons.check_box_rounded), findsNWidgets(2));
  });

  testWidgets('author edit sheet paints the theme background', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        home: const Scaffold(body: AuthorEditSheet(mangaId: 'm1')),
      ),
    );
    await tester.pumpAndSettle();
    final sheet = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(AuthorEditSheet),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = sheet.decoration! as BoxDecoration;
    expect(
      decoration.color,
      Theme.of(
        tester.element(find.byType(AuthorEditSheet)),
      ).scaffoldBackgroundColor,
    );
  });
}
