import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/models/local_image.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_author.dart';
import 'package:manga_reader/models/manga_filter.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/models/manga_metadata.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/service/manga_filter_service.dart';

Manga _manga(String id, {int? authorId, List<int> tags = const [], String group = '默认分组'}) {
  return Manga(
    id: MangaId(id),
    path: id,
    title: id,
    size: 1,
    lastReadPage: 0,
    pageCount: 1,
    groupName: group,
    cover: const LocalImage(path: 'c.jpg'),
    metadata: MangaMetadata(
      author: authorId == null ? null : MangaAuthor(id: authorId, name: 'A$authorId'),
      tags: [for (final t in tags) MangaTag(id: t, name: 'T$t', color: 0xFF1D9BF0)],
    ),
  );
}

void main() {
  final service = MangaFilterService();
  final mangas = [
    _manga('1', authorId: 1, tags: [1, 2]),
    _manga('2', authorId: 2, tags: [1]),
    _manga('3', tags: [2]),
    _manga('4', authorId: 1, group: '收藏'),
  ];

  test('author and tag filters combine with AND', () {
    final result = service.apply(
      mangas: mangas,
      filter: const MangaFilter(authorId: 1, tagIds: {1}),
    );
    expect(result.map((e) => e.id.value), ['1']);
  });

  test('tag any and all modes', () {
    expect(
      service.apply(mangas: mangas, filter: const MangaFilter(tagIds: {1, 2})).length,
      3,
    );
    expect(
      service
          .apply(
            mangas: mangas,
            filter: const MangaFilter(tagIds: {1, 2}, tagMatchMode: TagMatchMode.all),
          )
          .map((e) => e.id.value),
      ['1'],
    );
  });

  test('group filter is applied before metadata filters', () {
    final result = service.apply(
      mangas: mangas,
      groupName: '收藏',
      filter: const MangaFilter(authorId: 1),
    );
    expect(result.single.id.value, '4');
  });
}
