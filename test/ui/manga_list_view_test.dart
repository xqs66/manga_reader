import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/models/manga_metadata.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/ui/layout/list/components/manga_list_tags.dart';
import 'package:manga_reader/ui/layout/list/components/manga_list_tile_card.dart';
import 'package:manga_reader/ui/layout/list/components/manga_list_view.dart';
import 'package:manga_reader/ui/layout/list/components/selected_item_decoration.dart';
import 'package:manga_reader/ui/widgets/cover_image.dart';
import 'package:manga_reader/ui/widgets/tag_chip.dart';

final tags = List.generate(
  30,
  (i) => MangaTag(id: i, name: 'Tag$i', color: 0xff445599),
);
final manga = Manga(
  id: MangaId.fromPath('volume'),
  path: 'volume',
  title: 'Title',
  pageCount: 123,
  lastReadPage: 0,
  size: 12345,
  groupName: '',
  cover: const LocalImage(),
  metadata: MangaMetadata(tags: tags),
);

void main() {
  setUp(() {
    final previous = metadataSetting;
    addTearDown(() => metadataSetting = previous);
    metadataSetting = MetadataSetting()
      ..titleMode = MangaTitleMode.parsed.obs
      ..showAuthor = true.obs
      ..showListTags = true.obs;
  });

  testWidgets(
    'jumps over intermediate rows with tags and allows larger fonts to grow',
    (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final built = <int>[];
      Future<void> render(double scale) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SizedBox(
                width: 360,
                child: MangaListView(
                  scrollController: controller,
                  mangas: List.filled(1000, manga),
                  tileBuilder: (_, index, manga) {
                    built.add(index);
                    return SelectedItemDecoration(
                      isSelected: true,
                      child: MangaListTileCard(manga: manga),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await render(1);
      expect(
        tester.widget<ListView>(find.byType(ListView)).itemExtent,
        UiConfig.mangaListItemExtent,
      );
      built.clear();
      controller.jumpTo(800 * UiConfig.mangaListItemExtent);
      await tester.pump();
      expect(built, contains(800));
      expect(built.length, lessThan(20));
      expect(tester.takeException(), isNull);
      controller.jumpTo(0);
      await tester.pump();
      await render(1.5);
      expect(tester.widget<ListView>(find.byType(ListView)).itemExtent, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('compact labels match the original chips', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              RepaintBoundary(
                key: const ValueKey('original'),
                child: SizedBox(
                  width: 180,
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final tag in tags.take(4))
                        TagChip(tag: tag, compact: true),
                    ],
                  ),
                ),
              ),
              RepaintBoundary(
                key: const ValueKey('painted'),
                child: SizedBox(
                  width: 180,
                  child: MangaListTags(tags: tags.take(4).toList()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final reference = tester
        .renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('original')),
        )
        .toImageSync();
    addTearDown(reference.dispose);
    await expectLater(
      find.byKey(const ValueKey('painted')),
      matchesReferenceImage(reference),
    );
  });

  testWidgets(
    'two lines reserve space for the counter and support taps in both directions',
    (tester) async {
      int? tapped;
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Directionality(
                textDirection: direction,
                child: SizedBox(
                  width: 180,
                  child: MangaListTags(
                    tags: tags,
                    onTap: (tag) => tapped = tag.id,
                  ),
                ),
              ),
            ),
          ),
        );
        final strip = find.byType(MangaListTags);
        expect(tester.getSize(strip), const Size(180, 36));
        final paint = tester.widget<CustomPaint>(
          find.descendant(of: strip, matching: find.byType(CustomPaint)),
        );
        final cells = paint.painter!.semanticsBuilder!(paint.size);
        expect(
          cells.last.properties.label,
          '+${tags.length - cells.length + 1}',
        );
        expect(cells.last.rect.bottom, 36);
        expect(cells.last.rect.overlaps(cells[cells.length - 2].rect), isFalse);
        expect(cells.first.properties.label, 'Tag0');
        for (final index in [0, cells.length - 2]) {
          tapped = null;
          await tester.tapAt(
            tester.getTopLeft(strip) + cells[index].rect.center,
          );
          expect(tapped, index);
        }
        cells.first.properties.onTap!();
        expect(tapped, 0);
      }
    },
  );

  testWidgets('tagged rows keep gaps between title, tags and footer', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              height: UiConfig.mangaListCardHeight,
              child: MangaListTileCard(manga: manga),
            ),
          ),
        ),
      ),
    );
    final card = tester.getRect(find.byType(MangaListTileCard));
    expect(card.height, UiConfig.mangaListCardHeight);
    final title = tester.getRect(find.text('Title'));
    final tags = tester.getRect(find.byType(MangaListTags));
    final footer = tester.getRect(find.text('123P'));
    expect(tags.top - title.bottom, greaterThanOrEqualTo(8));
    expect(footer.top - tags.bottom, greaterThanOrEqualTo(8));
    final cover = tester.getRect(find.byType(CoverImage));
    expect(cover.height, card.height - 24);
    expect(cover.top, title.top);
    expect(cover.bottom, greaterThanOrEqualTo(footer.bottom));
  });
}
