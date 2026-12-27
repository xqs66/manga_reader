import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/enums/sort_mode.dart';
import 'package:manga_reader/core/repository/manga_repository.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/core/utils/file_util.dart';
import 'package:manga_reader/models/category_works_args.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/read_info.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:manga_reader/ui/layout/manga_list_layout/manga_list_layout_controller.dart';
import 'package:manga_reader/ui/pages/metadata/category_works_page_state.dart';
import 'package:manga_reader/ui/widgets/manga_info_sheet.dart';
import 'package:manga_reader/ui/widgets/sheets/tag_picker_sheet.dart';

class CategoryWorksPageController
    extends MangaListLayoutController<CategoryWorksPageState> {
  @override
  final state = CategoryWorksPageState();
  late final String? parentPath;

  @override
  List<Manga> get searchSource => state.mangas;

  List<Manga> get visibleMangas =>
      state.isSearchMode ? state.searchedMangas : state.mangas;

  @override
  void onVisibleMangasChanged() => _pruneHiddenSelection();

  MetadataRepository get _repo => Get.isRegistered<MetadataRepository>()
      ? Get.find<MetadataRepository>()
      : metadataRepo;

  @override
  void onInit() {
    super.onInit();
    final args = CategoryWorksArgs.from(Get.arguments);
    parentPath = args.parentPath;
    state.title = args.title;
    state.authorId = args.authorId;
    state.unidentifiedAuthor = args.unidentifiedAuthor;
    state.tagId = args.tagId;
    state.untagged = args.untagged;
  }

  @override
  void onReady() {
    super.onReady();
    reload();
  }

  Future<void> reload() async {
    final result = await _repo.loadCategoryMangas(
      parentPath: parentPath,
      authorId: state.authorId,
      unidentifiedAuthor: state.unidentifiedAuthor,
      tagId: state.tagId,
      untagged: state.untagged,
    );
    if (result is! Ok<List<Manga>>) return;
    state.mangas = result.value;
    _applySort();
    refreshSearchResults();
    _pruneHiddenSelection();
    update([bodyId, appBarId]);
  }

  void _pruneHiddenSelection() {
    if (!state.isSelectMode) return;
    final visible = {for (final m in visibleMangas) m.id};
    state.selectedMangaIds.removeWhere((id) => !visible.contains(id));
  }

  List<String> _selectedVisibleIds() {
    _pruneHiddenSelection();
    final visible = {for (final m in visibleMangas) m.id};
    return [
      for (final id in state.selectedMangaIds)
        if (visible.contains(id)) id.value,
    ];
  }

  void handleSort(SortMode mode) {
    if (state.sortMode == mode) {
      state.sortAscending = !state.sortAscending;
    } else {
      state.sortMode = mode;
      state.sortAscending = mode != SortMode.lastRead && mode != SortMode.modifiedTime;
    }
    _applySort();
    refreshSearchResults();
    update([bodyId, appBarId]);
  }

  bool _showOriginalName() {
    try {
      return metadataSetting.showOriginalName;
    } catch (_) {
      return false;
    }
  }

  void _applySort() {
    int cmp(Manga a, Manga b) {
      return switch (state.sortMode) {
        SortMode.title => FileUtil.naturalCompare(
            a.displayTitle(showOriginalName: _showOriginalName()),
            b.displayTitle(showOriginalName: _showOriginalName()),
          ),
        SortMode.lastRead => (a.lastReadTime ?? DateTime(2000))
            .compareTo(b.lastReadTime ?? DateTime(2000)),
        SortMode.pageCount => a.pageCount.compareTo(b.pageCount),
        SortMode.modifiedTime => (a.modifiedTime ?? DateTime(2000))
            .compareTo(b.modifiedTime ?? DateTime(2000)),
        SortMode.random => 0,
      };
    }
    if (state.sortAscending) {
      state.mangas.sort(cmp);
    } else {
      state.mangas.sort((a, b) => cmp(b, a));
    }
  }

  void toggleSelectMode() {
    state.isSelectMode = !state.isSelectMode;
    if (!state.isSelectMode) state.selectedMangaIds.clear();
    update([appBarId, bodyId]);
  }

  void handleSelectManga(Manga manga) {
    if (state.selectedMangaIds.contains(manga.id)) {
      state.selectedMangaIds.remove(manga.id);
    } else {
      state.selectedMangaIds.add(manga.id);
    }
    update([appBarId, bodyId]);
  }

  void handleLongPressManga(Manga manga) {
    if (state.isSelectMode) return;
    state.isSelectMode = true;
    state.selectedMangaIds.add(manga.id);
    update([appBarId, bodyId]);
  }

  void handleSelectAll() {
    final list = visibleMangas;
    if (state.selectedMangaIds.length == list.length && list.isNotEmpty) {
      state.selectedMangaIds.clear();
    } else {
      state.selectedMangaIds
        ..clear()
        ..addAll(list.map((e) => e.id));
    }
    update([appBarId, bodyId]);
  }

  Future<void> handleOpenMangaInfo(Manga manga) async {
    var current = manga;
    await MangaInfoSheet.show(
      manga: current,
      onRename: (name) async {
        final result = await renameManga(current, name);
        final renamed = result.okValue;
        if (renamed != null) current = renamed;
        return result;
      },
    );
    if (!isClosed) await reload();
  }

  Future<Result<Manga>> renameManga(Manga manga, String name) async {
    final repo = Get.find<MangaRepository>();
    final images = await repo.getMangaImagesAsync(manga);
    if (images.isEmpty) return const Err(AppStrings.renameBusy);
    final result = await repo.renameManga(manga, name, images);
    if (result is Err<RenamedManga>) return Err(result.message, result.error);
    return Ok(result.okValue!.manga);
  }

  void handleOpenAuthor(Manga manga) {
    final author = manga.metadata?.author;
    if (author == null) return;
    Get.toNamed(
      Routes.categoryWorks,
      arguments: CategoryWorksArgs(
        parentPath: parentPath,
        authorId: author.id,
        title: author.name,
      ),
      preventDuplicates: false,
    );
  }

  Future<void> handleMangaTap(Manga manga) async {
    if (state.isSelectMode) {
      handleSelectManga(manga);
      return;
    }
    final startIndex =
        readSetting.continueFromLastRead.value ? manga.lastReadPage : 0;
    await Get.toNamed(
      Routes.reader,
      arguments: ReadInfo(
        mangaInfo: manga,
        pageCount: manga.pageCount,
        lastReadIndex: startIndex,
      ),
    );
    if (!isClosed) await reload();
  }

  Future<void> editSelectedTags() async {
    final ids = _selectedVisibleIds();
    if (ids.isEmpty) {
      Fluttertoast.showToast(msg: AppStrings.selectMangaFirst);
      return;
    }
    final changed = await TagPickerSheet.show(ids);
    if (changed) await reload();
  }
}
