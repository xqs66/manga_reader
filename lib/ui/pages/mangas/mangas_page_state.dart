import 'package:manga_reader/core/enums/sort_mode.dart';
import 'package:manga_reader/models/discovered_server.dart';
import 'package:manga_reader/models/manga_filter.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/ui/layout/manga_list_layout/manga_list_layout_state.dart';
import 'package:manga_reader/models/manga.dart';

class MangasPageState extends MangaListLayoutState {
  Set<String> displayGroups = {};

  List<String> groups = [];

  Set<MangaId> selectedMangaIds = {};

  bool isAtRoot = true;

  String? currentPath;

  bool isSelectMode = false;

  bool isSelectedAllOf(List<Manga> visible) =>
      visible.isNotEmpty && selectedMangaIds.length == visible.length;

  /// Selected mangas in pick order (LinkedHashSet insertion order), so a merge
  /// numbers pages in the sequence the user selected them.
  List<Manga> get selectedMangas {
    final byId = {for (final m in mangas) m.id: m};
    final result = <Manga>[];
    for (final id in selectedMangaIds) {
      final manga = byId[id];
      if (manga != null) result.add(manga);
    }
    return result;
  }

  int selectionOrderOf(MangaId id) {
    var order = 0;
    for (final selectedId in selectedMangaIds) {
      order++;
      if (selectedId == id) return order;
    }
    return 0;
  }

  bool toDefaultGroupOnceDelete = true;

  bool get deleteOnceGroupDeleted => !toDefaultGroupOnceDelete;

  bool isRefreshing = false;

  bool mergeOutputAsZip = false;
  bool mergeDeleteSource = false;
  int mergeProgress = 0;
  int mergeTotal = 0;

  String? currentGridGroup;

  SortMode sortMode = SortMode.title;
  bool sortAscending = true;

  /// Whether the current manga list is from a remote LAN server.
  bool isRemotePath = false;

  /// Currently connected LAN servers.
  List<DiscoveredServer> connectedServers = [];

  /// The server currently being browsed (for disconnect on error).
  DiscoveredServer? currentServer;

  MangaFilter filter = const MangaFilter();

  int authorCount = 0;
  int tagCount = 0;
}
