import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/models/manga_metadata.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/ui/pages/metadata/category_works_page_controller.dart';

Manga _book(String id) {
  return Manga(
    id: MangaId(id),
    path: 'shelf/$id',
    title: id,
    size: 1,
    lastReadPage: 0,
    pageCount: 1,
    groupName: '默认分组',
    cover: const LocalImage(path: 'cover.jpg'),
    metadata: const MangaMetadata(
      tags: [MangaTag(id: 1, name: '旅行', color: 0xFF1D9BF0)],
    ),
  );
}

void main() {
  tearDown(Get.reset);

  test('category reload drops hidden selected mangas', () async {
    final controller = Get.put(CategoryWorksPageController());
    controller.state.mangas = [_book('a'), _book('b')];
    controller.state.isSelectMode = true;
    controller.state.selectedMangaIds.addAll([
      const MangaId('a'),
      const MangaId('b'),
    ]);
    controller.state.mangas = [_book('b')];
    controller.onVisibleMangasChanged();
    expect(controller.state.selectedMangaIds, {const MangaId('b')});
    expect(controller.visibleMangas, hasLength(1));
  });

  test('long press enters selection with the pressed manga', () {
    final controller = Get.put(CategoryWorksPageController());
    final manga = _book('a');
    controller.state.mangas = [manga, _book('b')];
    controller.handleLongPressManga(manga);
    expect(controller.state.isSelectMode, isTrue);
    expect(controller.state.selectedMangaIds, {manga.id});
  });
}
