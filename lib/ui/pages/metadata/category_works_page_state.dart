import 'package:manga_reader/core/enums/sort_mode.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/ui/layout/manga_list_layout/manga_list_layout_state.dart';

class CategoryWorksPageState extends MangaListLayoutState {
  String title = '';
  int? authorId;
  bool unidentifiedAuthor = false;
  int? tagId;
  bool untagged = false;
  bool isSelectMode = false;
  Set<MangaId> selectedMangaIds = {};
  SortMode sortMode = SortMode.title;
  bool sortAscending = true;

  List<Manga> get selectedMangas {
    final byId = {for (final m in mangas) m.id: m};
    return [
      for (final id in selectedMangaIds)
        if (byId[id] != null) byId[id]!,
    ];
  }

  int selectionOrderOf(MangaId id) {
    var order = 0;
    for (final selectedId in selectedMangaIds) {
      order++;
      if (selectedId == id) return order;
    }
    return 0;
  }
}
