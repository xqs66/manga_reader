import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_filter.dart';

class MangaFilterService {
  List<Manga> apply({
    required List<Manga> mangas,
    String? groupName,
    MangaFilter filter = const MangaFilter(),
    String keyword = '',
  }) {
    Iterable<Manga> result = mangas;
    if (groupName != null) {
      result = result.where((m) => m.groupName == groupName);
    }
    if (filter.unidentifiedAuthor) {
      result = result.where((m) => m.metadata?.author == null);
    } else if (filter.authorId != null) {
      result = result.where((m) => m.metadata?.author?.id == filter.authorId);
    }
    if (filter.untagged) {
      result = result.where((m) => (m.metadata?.tags ?? const []).isEmpty);
    } else if (filter.tagIds.isNotEmpty) {
      result = result.where((m) {
        final ids = {for (final t in m.metadata?.tags ?? const []) t.id};
        if (filter.tagMatchMode == TagMatchMode.all) {
          return filter.tagIds.every(ids.contains);
        }
        return filter.tagIds.any(ids.contains);
      });
    }
    final kw = keyword.trim();
    if (kw.isNotEmpty) {
      result = result.where((m) => m.matchesKeyword(kw));
    }
    return result.toList();
  }
}

final mangaFilterService = MangaFilterService();
