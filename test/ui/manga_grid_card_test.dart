import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/ui/layout/grid/components/manga_grid_card.dart';

final manga = Manga(
  id: const MangaId('book'),
  path: '/books/book',
  title: 'book',
  size: 1,
  lastReadPage: 0,
  pageCount: 12,
  groupName: '默认分组',
  cover: const LocalImage(),
);

void main() {
  setUp(() {
    final previous = metadataSetting;
    addTearDown(() => metadataSetting = previous);
    metadataSetting = MetadataSetting()
      ..titleMode = MangaTitleMode.parsed.obs
      ..showAuthor = false.obs
      ..showListTags = true.obs;
  });

  testWidgets('grid cover info button opens details without opening the book', (
    tester,
  ) async {
    var opened = 0;
    var info = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MangaGridCard(
            manga: manga,
            width: 130,
            onTap: () => opened++,
            onInfoTap: () => info++,
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip(AppStrings.mangaInfo));
    expect(info, 1);
    expect(opened, 0);
    await tester.tap(find.text('book'));
    expect(opened, 1);
  });

  testWidgets('selecting hides the grid cover info button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MangaGridCard(
            manga: manga,
            width: 130,
            selecting: true,
            onInfoTap: () {},
          ),
        ),
      ),
    );
    expect(find.byTooltip(AppStrings.mangaInfo), findsNothing);
  });
}
