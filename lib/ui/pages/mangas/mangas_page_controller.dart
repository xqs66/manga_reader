import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/utils/common_prefix.dart';
import 'package:manga_reader/core/utils/file_util.dart';
import 'package:manga_reader/core/utils/log_util.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:manga_reader/core/enums/sort_mode.dart';
import 'package:manga_reader/core/repository/manga_repository.dart';
import 'package:manga_reader/core/repository/remote_manga_repository.dart';
import 'package:manga_reader/service/lan_client_service.dart';
import 'package:manga_reader/models/discovered_server.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_deletion.dart';
import 'package:manga_reader/models/manga_filter.dart';
import 'package:manga_reader/models/manga_id.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/service/manga_filter_service.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/models/read_info.dart';
import 'package:manga_reader/ui/layout/manga_list_layout/manga_list_layout_controller.dart';
import 'package:manga_reader/ui/pages/mangas/mangas_page_state.dart';
import 'package:manga_reader/ui/pages/home/home_page_controller.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/models/category_works_args.dart';
import 'package:manga_reader/settings/path_setting.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:manga_reader/core/constants/constants.dart';
import 'package:manga_reader/ui/widgets/dialogs/loading_dialog.dart';
import 'package:manga_reader/ui/widgets/dialogs/merge_progress_dialog.dart';
import 'package:manga_reader/ui/widgets/manga_info_sheet.dart';
import 'package:manga_reader/ui/widgets/sheets/tag_picker_sheet.dart';

class MangasPageController
    extends MangaListLayoutController<MangasPageState> {
  final MangaRepository _repo;
  final String? remotePath;

  MangasPageController({MangaRepository? repo, this.remotePath})
      : _repo = repo ?? Get.find<MangaRepository>() {
    state.isRemotePath = remotePath != null;
  }

  @override
  final state = MangasPageState();

  final listScrollController = ScrollController();

  Map<MangaId, int> _mangaIndices = {};

  // Keep positions, not snapshots: reading progress can replace a manga in
  // place. Reindex lazily after a sort, insertion or directory change.
  Manga currentManga(Manga fallback) {
    final mangas = state.mangas;
    final index = _mangaIndices[fallback.id];
    if (index != null &&
        index < mangas.length &&
        mangas[index].id == fallback.id) {
      return mangas[index];
    }
    _mangaIndices = {for (final (i, manga) in mangas.indexed) manga.id: i};
    final updated = _mangaIndices[fallback.id];
    return updated == null ? fallback : mangas[updated];
  }

  final mangaIdPrefix = 'Manga';
  final groupIdPrefix = 'Group';
  final mangasInGroupIdPrefix = 'MangasInGroup';
  final deleteGroupDialogId = 'deleteGroupDialogId';
  final refreshProgressId = 'refreshProgressId';
  final mergeDialogId = 'mergeDialogId';
  final mergeProgressId = 'mergeProgressId';

  final mergeNameController = TextEditingController();
  bool _isMerging = false;

  int _directoryVersion = 0;
  final _listeners = <Worker>[];

  @override
  void onClose() {
    _directoryVersion++;
    for (final listener in _listeners) {
      listener.dispose();
    }
    state.searchTextController.dispose();
    listScrollController.dispose();
    mergeNameController.dispose();
    super.onClose();
  }

  @override
  void onInit() {
    super.onInit();
    _restoreSort();
    _listeners.add(ever(readSetting.bookshelfLayout, (_) {
      update([bodyId, appBarId]);
    }));
    try {
      _listeners.add(ever(metadataSetting.titleMode, (_) => _applySort()));
      _listeners.add(ever(metadataSetting.showAuthor, (_) => update([bodyId])));
      _listeners.add(ever(metadataSetting.showListTags, (_) => update([bodyId])));
    } catch (_) {}
    if (state.isRemotePath) return;
    state.savedServers = pathSetting.readSavedServers();
    try {
      _listeners.add(ever(pathSetting.paths, (_) {
        if (!isClosed) syncLocalDirectory();
      }));
    } catch (_) {}
  }

  @override
  void onReady() {
    super.onReady();
    if (isClosed || state.currentPath != null) return;
    if (remotePath != null) {
      enterMangaDir(remotePath!);
    } else {
      _restoreDirectory();
    }
  }

  MetadataRepository get _metadataRepo =>
      Get.isRegistered<MetadataRepository>()
          ? Get.find<MetadataRepository>()
          : metadataRepo;

  Future<List<Manga>> _attachMetadata(List<Manga> mangas) async {
    if (!Get.isRegistered<MetadataRepository>()) return mangas;
    final result = await _metadataRepo.attachMetadata(mangas);
    return result.okValue ?? mangas;
  }

  Future<void> refreshVisibleMetadata() async {
    if (state.isRemotePath) return;
    final version = _directoryVersion;
    final path = state.currentPath;
    final attached = await _attachMetadata(state.mangas);
    if (version != _directoryVersion) return;
    state.mangas = attached;
    if (path != null) {
      _repo.replaceCachedMangas(path, state.mangas);
    }
    refreshSearchResults();
    _pruneHiddenSelection();
    update([
      bodyId,
      appBarId,
      for (final manga in state.mangas) '$mangaIdPrefix::${manga.id}',
    ]);
  }

  List<String> get localPaths {
    try {
      return pathSetting.paths.toList();
    } catch (_) {
      return const [];
    }
  }

  bool get canSwitchDirectory => !state.isRemotePath && localPaths.length > 1;

  String get shelfTitle {
    final path = state.currentPath;
    if (path == null || (!canSwitchDirectory && !state.isRemotePath)) {
      return AppStrings.bookshelf;
    }
    return directoryName(path);
  }

  String directoryName(String path) {
    final name = p.posix.basename(path.replaceAll('\\', '/'));
    return name.isEmpty ? path : name;
  }

  int mangaCount(String path) => _repo.cachedMangaCount(path);

  Future<void> handleAddDirectory() async {
    final dir = await FileUtil.selectDir();
    if (dir == null) return;
    try {
      await runWithLoading(() => pathSetting.addPath(dir.path));
    } catch (error) {
      LogUtil.e(AppStrings.loadMangasFailed, error: error);
      Fluttertoast.showToast(msg: AppStrings.loadMangasFailed);
    }
  }

  Future<void> handleDirectorySelected(String path) async {
    if (!localPaths.contains(path)) return;
    await enterMangaDir(path);
  }

  void openAuthors() {
    Get.toNamed(Routes.authors, arguments: state.currentPath);
  }

  void openTags() {
    Get.toNamed(Routes.tags, arguments: state.currentPath);
  }

  void handleOpenAuthor(Manga manga) {
    final author = manga.metadata?.author;
    if (author == null) return;
    Get.toNamed(
      Routes.categoryWorks,
      arguments: CategoryWorksArgs(
        parentPath: state.currentPath,
        authorId: author.id,
        title: author.name,
      ),
    );
  }

  Future<bool> prepareLanBookshelf() async {
    if (state.savedServers.isNotEmpty) return true;
    await openAddServer();
    return false;
  }

  Future<void> syncLocalDirectory() async {
    if (state.isRemotePath) return;
    final paths = localPaths;
    if (paths.contains(state.currentPath)) {
      update([appBarId]);
    } else if (paths.isNotEmpty) {
      await enterMangaDir(paths.first);
    } else {
      _resetDirectory(null);
      _clearSavedDirectory();
    }
  }

  bool get canPopShelf =>
      !state.isSearchMode && !state.isSelectMode && state.currentGridGroup == null;

  void handleShelfBack() {
    if (state.isSearchMode) {
      toggleSearchMode();
    } else if (state.isSelectMode) {
      toggleSelectMode();
    } else if (state.currentGridGroup != null) {
      backFromGridGroup();
    } else if (state.isRemotePath) {
      Get.back();
    }
  }

  void _restoreSort() {
    state.sortMode = readSetting.readBookshelfSortMode();
    state.sortAscending = readSetting.readBookshelfSortAscending();
  }

  void _saveSort() {
    if (state.isRemotePath) return;
    readSetting.saveBookshelfSort(state.sortMode, state.sortAscending);
  }

  Future<void> _restoreDirectory() async {
    // Local scan finishes before runApp.
    final path = readSetting.readLastSourcePath();
    if (path == null) {
      await syncLocalDirectory();
      return;
    }
    if (!_repo.hasCachedDirectory(path)) {
      _clearSavedDirectory();
      await syncLocalDirectory();
      return;
    }
    await enterMangaDir(path, restoredGroup: readSetting.readLastGroupName());
  }

  void _clearSavedDirectory() {
    readSetting.clearLastSourcePath();
    readSetting.clearLastGroupName();
  }

  Future<void> handlePopNext() async {
    if (state.loadingDirectory) return;
    if (state.currentPath == null) {
      await syncLocalDirectory();
      return;
    }
    if (state.isRemotePath) return _reloadRemoteMangas();
    final version = _directoryVersion;
    final path = state.currentPath;
    if (path == null || !_repo.hasCachedDirectory(path)) {
      await syncLocalDirectory();
      return;
    }
    final attached = await _attachMetadata(_repo.cachedMangas(path));
    if (version != _directoryVersion) return;
    state.mangas = attached;
    _repo.replaceCachedMangas(path, state.mangas);
    _applySort();
    await _syncGroupsFromPath();
    if (version == _directoryVersion) {
      _pruneHiddenSelection();
      update([bodyId, appBarId]);
    }
  }

  void _resetDirectory(String? path) {
    _directoryVersion++;
    if (state.isSearchMode) toggleSearchMode();
    if (state.isSelectMode) toggleSelectMode();
    state.selectedMangaIds.clear();
    state.filter = const MangaFilter();
    state.isRefreshing = false;
    state.currentPath = path;
    state.loadingDirectory = path != null;
    state.currentGridGroup = null;
    state.groups = [];
    state.displayGroups.clear();
    state.mangas = [];
    _mangaIndices.clear();
    update([bodyId, appBarId, refreshProgressId]);
  }

  Future<void> enterMangaDir(String path, {String? restoredGroup}) async {
    if (state.currentPath == path) return;
    _resetDirectory(path);
    final version = _directoryVersion;
    if (state.isRemotePath) {
      final result = await _repo.loadMangasInDir(Directory(path));
      if (version != _directoryVersion) return;
      if (result is Ok<List<Manga>>) {
        state.mangas = result.value.toList();
      } else {
        state.mangas = [];
        Fluttertoast.showToast(msg: AppStrings.loadRemoteMangasFailed);
      }
      // Extract groups from manga data for remote paths
      _extractGroupsFromMangas();
    } else {
      final attached = await _attachMetadata(_repo.cachedMangas(path));
      if (version != _directoryVersion) return;
      state.mangas = attached;
      _repo.replaceCachedMangas(path, state.mangas);
      await _syncGroupsFromPath();
      if (version != _directoryVersion) return;
      readSetting.saveLastSourcePath(path);
      if (restoredGroup != null && state.groups.contains(restoredGroup)) {
        state.currentGridGroup = restoredGroup;
      } else {
        readSetting.clearLastGroupName();
      }
    }

    state.loadingDirectory = false;
    if (state.sortMode == SortMode.random) {
      state.mangas.shuffle(Random());
    }
    _applySort();
    update([appBarId]);
  }

  void _extractGroupsFromMangas() {
    final groupNames = state.mangas.map((m) => m.groupName).toSet().toList();
    if (groupNames.isEmpty) {
      state.groups = [Constants.defaultGroupName];
    } else {
      state.groups = groupNames;
      state.displayGroups.clear();
      state.displayGroups.addAll(groupNames);
    }
  }

  Future<void> _reloadRemoteMangas() async {
    final version = _directoryVersion;
    final path = state.currentPath;
    if (path == null) return;
    final result = await _repo.loadMangasInDir(Directory(path));
    if (version != _directoryVersion) return;
    if (result is Ok<List<Manga>>) {
      final mangas = result.value.toList();
      if (state.sortMode == SortMode.random) {
        final order = {for (final (i, m) in state.mangas.indexed) m.id: i};
        mangas.sort((a, b) => (order[a.id] ?? order.length)
            .compareTo(order[b.id] ?? order.length));
      }
      state.mangas = mangas;
      _extractGroupsFromMangas();
      if (state.currentGridGroup != null && !state.groups.contains(state.currentGridGroup)) {
        backFromGridGroup();
      }
      _applySort();
    } else {
      Fluttertoast.showToast(msg: AppStrings.connectFailedCheckServer);
    }
  }

  void enterGridGroup(String groupName) {
    state.currentGridGroup = groupName;
    if (!state.isRemotePath) readSetting.saveLastGroupName(groupName);
    refreshSearchResults();
    _pruneHiddenSelection();
    update([bodyId, appBarId]);
  }

  void backFromGridGroup() {
    state.currentGridGroup = null;
    if (!state.isRemotePath) readSetting.clearLastGroupName();
    refreshSearchResults();
    _pruneHiddenSelection();
    update([bodyId, appBarId]);
  }

  @override
  void onVisibleMangasChanged() => _pruneHiddenSelection();

  @override
  List<Manga> get searchSource => mangasForCurrentGrid;

  List<Manga> get mangasForCurrentGrid => mangaFilterService.apply(
        mangas: state.mangas,
        groupName: state.currentGridGroup,
        filter: state.filter,
      );

  List<Manga> get visibleMangas => state.isSearchMode
      ? state.searchedMangas
      : mangasForCurrentGrid;

  String authorNameOf(int id) {
    for (final manga in state.mangas) {
      if (manga.metadata?.author?.id == id) return manga.metadata!.author!.name;
    }
    return AppStrings.authors;
  }

  String tagNameOf(int id) {
    for (final manga in state.mangas) {
      for (final tag in manga.metadata?.tags ?? const <MangaTag>[]) {
        if (tag.id == id) return tag.name;
      }
    }
    return AppStrings.tags;
  }

  Future<void> editSelectedTags() async {
    if (state.selectedMangaIds.isEmpty) {
      Fluttertoast.showToast(msg: AppStrings.selectMangaFirst);
      return;
    }
    final changed = await TagPickerSheet.show(
      state.selectedMangaIds.map((e) => e.value).toList(),
    );
    if (changed) await refreshVisibleMetadata();
  }

  void applyFilter(MangaFilter filter) {
    state.filter = filter;
    refreshSearchResults();
    _pruneHiddenSelection();
    update([bodyId, appBarId]);
  }

  void clearFilter() => applyFilter(const MangaFilter());

  void removeAuthorFilter() {
    applyFilter(state.filter.copyWith(clearAuthor: true, unidentifiedAuthor: false));
  }

  void removeTagFilter(int tagId) {
    final next = {...state.filter.tagIds}..remove(tagId);
    applyFilter(state.filter.copyWith(tagIds: next, untagged: false));
  }

  void filterByTag(MangaTag tag) {
    applyFilter(state.filter.copyWith(tagIds: {tag.id}));
  }

  void _pruneHiddenSelection() {
    if (!state.isSelectMode) return;
    final visible = {for (final m in visibleMangas) m.id};
    state.selectedMangaIds.removeWhere((id) => !visible.contains(id));
  }

  List<Manga> _selectedVisibleMangas() {
    _pruneHiddenSelection();
    final visible = {for (final m in visibleMangas) m.id};
    return [
      for (final manga in state.selectedMangas)
        if (visible.contains(manga.id)) manga,
    ];
  }

  Future<void> _syncGroupsFromPath() async {
    final version = _directoryVersion;
    final path = state.currentPath;
    if (path == null) return;
    final result = await _repo.fetchGroups(path);
    if (version != _directoryVersion) return;
    if (result is Ok<List<GroupInfo>>) {
      final groups = result.value.map((g) => g.name).toList();
      if (!groups.contains(Constants.defaultGroupName)) {
        await _repo.addGroup(Constants.defaultGroupName, path);
        if (version != _directoryVersion) return;
        groups.insert(0, Constants.defaultGroupName);
      }
      state.groups = groups;
      state.displayGroups
        ..clear()
        ..addAll(result.value.where((g) => g.isExpanded).map((g) => g.name));
      if (state.currentGridGroup != null && !groups.contains(state.currentGridGroup)) {
        backFromGridGroup();
      }
    } else {
      LogUtil.e('Failed to fetch groups for path $path',
          error: (result as Err).error);
    }
  }

  Future<void> handleAddGroupToPath(String name, String path) async {
    final result = await _repo.addGroup(name, path);
    if (result is Ok) {
      if (!state.isRemotePath && state.currentPath == path) state.groups.add(name);
      update([bodyId]);
    }
  }

  Future<void> handleRenameGroupInPath(
    String oldName, String newName, String path) async {
    final added = await _repo.addGroup(newName, path);
    if (added is Err) {
      Fluttertoast.showToast(msg: added.message);
      return;
    }
    final mangas = _repo.cachedMangas(path);
    final ids =
        mangas.where((m) => m.groupName == oldName).map((m) => m.id).toSet();
    final result = await _repo.moveMangasToGroup(ids, newName);
    if (result is Ok) {
      await _repo.removeGroup(oldName, path);
      for (final m in mangas.where((m) => m.groupName == oldName)) {
        mangas[mangas.indexOf(m)] = m.copyWith(groupName: newName);
      }
      if (!state.isRemotePath && state.currentPath == path) {
        final index = state.groups.indexOf(oldName);
        if (index >= 0) state.groups[index] = newName;
        if (state.currentGridGroup == oldName) enterGridGroup(newName);
        refreshSearchResults();
      }
      update([bodyId, appBarId]);
    } else {
      await _repo.removeGroup(newName, path);
      Fluttertoast.showToast(msg: result.errMessage ?? AppStrings.moveGroupFailed);
    }
  }

  Future<void> handleDeleteGroupInPath(String groupName, String path) async {
    final mangas = _repo.cachedMangas(path);
    final members = mangas.where((m) => m.groupName == groupName).toList();
    if (state.toDefaultGroupOnceDelete) {
      final moved = await _repo.moveMangasToGroup(
        members.map((m) => m.id).toSet(), Constants.defaultGroupName);
      if (moved is Err) {
        Fluttertoast.showToast(msg: moved.message);
        return;
      }
      for (var i = 0; i < mangas.length; i++) {
        if (mangas[i].groupName == groupName) {
          mangas[i] = mangas[i].copyWith(groupName: Constants.defaultGroupName);
        }
      }
    } else {
      final deleted = await _repo.deleteMangas(members);
      final deletedIds = deleted.deletedIds(members);
      mangas.removeWhere((m) => deletedIds.contains(m.id));
      if (deleted is Err) {
        Fluttertoast.showToast(msg: deleted.message);
        refreshSearchResults();
        _pruneHiddenSelection();
        update([bodyId, appBarId]);
        return;
      }
    }
    final removed = await _repo.removeGroup(groupName, path);
    if (removed is Err) {
      Fluttertoast.showToast(msg: removed.message);
      return;
    }
    if (!state.isRemotePath && state.currentPath == path) {
      state.groups.remove(groupName);
      if (state.currentGridGroup == groupName) backFromGridGroup();
      refreshSearchResults();
    }
    update([bodyId, appBarId]);
  }

  Future<void> handleRenameGroup(String oldName, String newName) async {
    if (state.isRemotePath || !state.groups.contains(oldName)) return;
    final path = state.currentPath;
    if (path == null) return;
    await handleRenameGroupInPath(oldName, newName, path);
  }

  void toggleGroupExpand(int index) {
    final groupName = state.groups[index];
    if (state.displayGroups.contains(groupName)) {
      state.displayGroups.remove(groupName);
    } else {
      state.displayGroups.add(groupName);
    }
    _repo.updateGroupExpand(
      groupName, state.currentPath!, state.displayGroups.contains(groupName));
    update(['$groupIdPrefix::$groupName', '$mangasInGroupIdPrefix::$groupName']);
  }

  void toggleSelectMode() {
    if (state.isSelectMode) state.selectedMangaIds.clear();
    state.isSelectMode = !state.isSelectMode;
    Get.find<HomePageController>().toggleShowBottomBar();
    // Fire every individual GetBuilder so each item recomputes isSelected.
    // GetX batches the IDs into a single microtask — no per-call overhead.
    for (final m in mangasForCurrentGrid) {
      update(['$mangaIdPrefix::${m.id}']);
    }
    update([appBarId, bodyId]);
  }

  void openRandomManga() {
    final list = visibleMangas;
    if (list.isEmpty) return;
    handleMangaCardTap(list[Random().nextInt(list.length)]);
  }

  void openLastReadManga() {
    final list = visibleMangas;
    Manga? last;
    for (final m in list) {
      if (m.lastReadTime == null) continue;
      if (last == null || m.lastReadTime!.isAfter(last.lastReadTime!)) {
        last = m;
      }
    }
    if (last != null) {
      handleMangaCardTap(last);
    } else {
      Fluttertoast.showToast(msg: AppStrings.noHistory);
    }
  }

  void handleSort(SortMode mode) {
    if (mode == SortMode.random) {
      _shuffleMangas();
      return;
    }
    if (state.sortMode == mode) {
      state.sortAscending = !state.sortAscending;
    } else {
      state.sortMode = mode;
      // Time-based modes read best newest-first.
      state.sortAscending =
          mode != SortMode.lastRead && mode != SortMode.modifiedTime;
    }
    _applySort();
    _saveSort();
  }

  void _shuffleMangas() {
    state.sortMode = SortMode.random;
    state.sortAscending = false;
    _saveSort();
    state.mangas.shuffle(Random());
    _refreshViews();
  }

  void _applySort() {
    if (state.sortMode == SortMode.random) {
      // Random order is set once via _shuffleMangas / enterMangaDir.
      // _applySort on its own (e.g. from handlePopNext) must not re-shuffle
      // — just sync the cache and redraw.
      _refreshViews();
      return;
    }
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
    _refreshViews();
  }

  bool _showOriginalName() {
    try {
      return metadataSetting.showOriginalName;
    } catch (_) {
      return false;
    }
  }

  void _refreshViews() {
    // Local directories already share the service list. Never reinsert a
    // removed source when a previous route finishes refreshing.
    // Search results are a filtered view of [state.mangas], so they must be
    // re-derived after any reorder/addition/removal.
    refreshSearchResults();
    update([bodyId]);
  }

  void handleLongPressManga(Manga manga) {
    if (state.isRemotePath) return;
    if (state.selectedMangaIds.contains(manga.id)) {
      state.selectedMangaIds.remove(manga.id);
    } else {
      state.selectedMangaIds.add(manga.id);
    }
    toggleSelectMode();
  }

  void handleSelectManga(Manga manga) {
    if (state.selectedMangaIds.contains(manga.id)) {
      final idsToRefresh = [
        for (final id in state.selectedMangaIds) '$mangaIdPrefix::$id',
      ];
      state.selectedMangaIds.remove(manga.id);
      if (state.selectedMangaIds.isEmpty) {
        toggleSelectMode();
        return;
      }
      update([appBarId, ...idsToRefresh]);
      return;
    }
    state.selectedMangaIds.add(manga.id);
    update([appBarId, '$mangaIdPrefix::${manga.id}']);
  }

  void handleSelectAll() {
    final list = visibleMangas;
    if (state.isSelectedAllOf(list) || state.selectedMangaIds.length == list.length) {
      state.selectedMangaIds.clear();
    } else {
      state.selectedMangaIds.assignAll(list.map((e) => e.id));
    }
    update([appBarId, bodyId]);
  }

  Future<void> handleOpenMangaInfo(Manga manga) async {
    var current = manga;
    MangaTag? tappedTag;
    await MangaInfoSheet.show(
      manga: current,
      readOnly: state.isRemotePath,
      onRename: state.isRemotePath
          ? null
          : (name) async {
              final result = await renameManga(current, name);
              final renamed = result.okValue;
              if (renamed != null) current = renamed;
              return result;
            },
      onTagTap: state.isRemotePath
          ? null
          : (tag) {
              tappedTag = tag;
              Get.back();
            },
    );
    final tag = tappedTag;
    if (tag != null) {
      filterByTag(tag);
      return;
    }
    if (!state.isRemotePath) await refreshVisibleMetadata();
  }

  Future<Result<Manga>> renameManga(Manga manga, String name) async {
    if (state.isRemotePath) {
      return Err(AppStrings.remoteUnsupported(AppStrings.renameManga));
    }
    final images = await _repo.getMangaImagesAsync(manga);
    if (images.isEmpty) return const Err(AppStrings.renameBusy);
    final result = await _repo.renameManga(manga, name, images);
    if (result is Err<RenamedManga>) return Err(result.message, result.error);
    final renamed = result.okValue!.manga;
    final index = state.mangas.indexWhere((item) => item.id == manga.id);
    if (index >= 0) {
      state.mangas[index] = renamed;
      _mangaIndices.clear();
      _applySort();
    }
    return Ok(renamed);
  }

  void handleMangaCardTap(Manga manga) {
    final startIndex =
        readSetting.continueFromLastRead.value ? manga.lastReadPage : 0;
    Get.toNamed(Routes.reader,
        arguments: ReadInfo(
            mangaInfo: manga,
            pageCount: manga.pageCount,
            lastReadIndex: startIndex,
            repo: state.isRemotePath ? _repo : null));
  }

  Future<void> handleMoveMangasToGroup(String groupName) async {
    final selected = _selectedVisibleMangas();
    if (selected.isEmpty) {
      Fluttertoast.showToast(msg: AppStrings.selectManga);
      return;
    }
    if (!state.groups.contains(groupName)) {
      final added = await _repo.addGroup(groupName, state.currentPath!);
      if (added is Ok) state.groups.add(groupName);
    }
    final selectedIds = {for (final manga in selected) manga.id};
    final result = await _repo.moveMangasToGroup(selectedIds, groupName);
    if (result is Err) {
      Fluttertoast.showToast(msg: result.message);
      return;
    }
    _updateLocalMangasGroup(selectedIds, groupName);
    state.selectedMangaIds.clear();
    toggleSelectMode();
    update([bodyId]);
    Get.back();
  }

  void _updateLocalMangasGroup(Set<MangaId> ids, String groupName) {
    for (var i = 0; i < state.mangas.length; i++) {
      if (ids.contains(state.mangas[i].id)) {
        state.mangas[i] = state.mangas[i].copyWith(groupName: groupName);
      }
    }
  }

  Future<void> handleAddGroup(String? groupName) async {
    if (groupName == null || groupName.isEmpty) {
      Fluttertoast.showToast(msg: AppStrings.groupNameEmptyExclaim);
      return;
    }
    if (groupName.length > 20) {
      Fluttertoast.showToast(msg: AppStrings.groupNameTooLong);
      return;
    }
    final result = await _repo.addGroup(groupName, state.currentPath!);
    if (result is Err) {
      Fluttertoast.showToast(msg: result.message);
      return;
    }
    if (!state.groups.contains(groupName)) state.groups.add(groupName);
    update([bodyId]);
    Get.back();
  }

  void handleChangeDeleteGroupOption(bool toDefaultGroup) {
    state.toDefaultGroupOnceDelete = toDefaultGroup;
    update([deleteGroupDialogId]);
  }

  Future<void> handleDeleteGroup(String groupName) async {
    final path = state.currentPath;
    if (state.isRemotePath || path == null) return;

    Get.back(); // close confirm dialog
    await runWithLoading(() => handleDeleteGroupInPath(groupName, path),
        message: AppStrings.deleting);
  }

  Future<void> refreshMangas() async {
    final path = state.currentPath;
    if (state.isRefreshing || state.loadingDirectory || path == null) return;
    final version = _directoryVersion;
    state.isRefreshing = true;
    update([refreshProgressId]);

    try {
      if (state.isRemotePath) {
        await _reloadRemoteMangas();
      } else {
        final refreshed = await _repo.refreshMangasInDir(Directory(path));
        if (refreshed is Err) {
          Fluttertoast.showToast(msg: refreshed.message);
          return;
        }
        if (version != _directoryVersion) return;
        if (state.sortMode == SortMode.random) {
          _repo.shuffleCachedMangas(path);
        }
        await handlePopNext();
      }
    } finally {
      if (version == _directoryVersion) {
        state.isRefreshing = false;
        update([bodyId, refreshProgressId]);
      }
    }
  }

  Future<void> handleDeleteManga(Manga manga) async {
    Get.back(); // close confirm dialog
    await runWithLoading(() async {
      final result = await _repo.deleteManga(manga);
      if (result is Err) {
        Fluttertoast.showToast(msg: result.message);
        return;
      }
      state.mangas.removeWhere((m) => m.id == manga.id);
      // Keep search results in sync when deleting while searching.
      state.searchedMangas.removeWhere((m) => m.id == manga.id);
      update([bodyId]);
    }, message: AppStrings.deleting);
  }

  // ── LAN server methods ──

  Future<void> _saveServers() async {
    await pathSetting.saveSavedServers(state.savedServers);
  }

  void removeConnectedServer(DiscoveredServer server) {
    state.savedServers.remove(server);
    _saveServers();
    update([serversId]);
  }

  static const serversId = 'savedServers';
  bool _openingServer = false;

  Future<void> openAddServer() async {
    final result = await Get.toNamed(Routes.lanDiscovery);
    if (result is! DiscoveredServer) return;
    state.savedServers.remove(result);
    state.savedServers.add(result);
    await _saveServers();
    await onServerTap(result);
  }

  Future<void> onServerTap(DiscoveredServer server) async {
    if (_openingServer) return;
    _openingServer = true;
    final client = LanClientService(
      host: server.host,
      port: server.port,
      token: server.token,
    );
    try {
      final ok = await runWithLoading(client.healthCheck);
      if (ok != true) {
        Fluttertoast.showToast(msg: AppStrings.serverOffline);
        return;
      }
      final path = await Get.toNamed(Routes.lanServerPaths, arguments: server);
      if (path is String) {
        await Get.toNamed(Routes.lanBookshelf,
          arguments: (path: path, repo: RemoteMangaRepository(client)));
      }
    } finally {
      client.dispose();
      _openingServer = false;
    }
  }

  // ── Delete methods ──

  Future<void> handleDeleteMangas() async {
    final mangasToDelete = _selectedVisibleMangas();
    Get.back(); // close confirm dialog
    if (mangasToDelete.isEmpty) return;
    await runWithLoading(() async {
      final result = await _repo.deleteMangas(mangasToDelete);
      final deleted = result.deletedIds(mangasToDelete);
      _removeMangasFromLists(deleted);
      if (result is Err) {
        Fluttertoast.showToast(msg: result.message);
        update([bodyId, appBarId]);
        return;
      }
      state.selectedMangaIds.clear();
      toggleSelectMode();
      update([bodyId]);
    }, message: AppStrings.deleting);
  }

  // ── Merge methods ──

  /// Clears the merge dialog controls before it is opened, so cancelling and
  /// reopening never shows values left over from a previous attempt.
  void prepareMergeDialog() {
    mergeNameController.clear();
    state.mergeOutputAsZip = false;
    state.mergeDeleteSource = false;
  }

  void handleFillMergeCommonPrefix() {
    final prefix = commonPrefix(
      _selectedVisibleMangas().map((manga) => manga.title),
    );
    mergeNameController.value = TextEditingValue(
      text: prefix,
      selection: TextSelection.collapsed(offset: prefix.length),
    );
  }

  void handleToggleMergeOutputAsZip(bool? value) {
    state.mergeOutputAsZip = value ?? false;
    update([mergeDialogId]);
  }

  void handleToggleMergeDeleteSource(bool? value) {
    state.mergeDeleteSource = value ?? false;
    update([mergeDialogId]);
  }

  /// Merges the selected mangas into a new collection placed in the directory
  /// currently being browsed.
  Future<void> handleMergeSelected() async {
    if (_isMerging) return;
    final name = mergeNameController.text.trim();
    if (name.isEmpty) {
      Fluttertoast.showToast(msg: AppStrings.enterCollectionName);
      return;
    }
    final nameError = _validateMergeName(name);
    if (nameError != null) {
      Fluttertoast.showToast(msg: nameError);
      return;
    }
    final path = state.currentPath;
    if (path == null) return;
    final selected = _selectedVisibleMangas();
    if (selected.isEmpty) {
      Fluttertoast.showToast(msg: AppStrings.selectMangasToMerge);
      return;
    }

    final outputPath = p.join(path, name);
    final finalPath = state.mergeOutputAsZip ? '$outputPath.zip' : outputPath;
    // ZIP mode writes into [outputPath] first and deletes it after packing, so
    // an existing directory there would be destroyed even when [finalPath] is
    // still free.
    if (Directory(outputPath).existsSync() ||
        File(outputPath).existsSync() ||
        Directory(finalPath).existsSync() ||
        File(finalPath).existsSync()) {
      Fluttertoast.showToast(msg: AppStrings.targetExists);
      return;
    }

    _isMerging = true;
    Get.back(); // close the input dialog
    state.mergeProgress = 0;
    state.mergeTotal = 0;
    Get.dialog(_buildMergeProgressDialog(), barrierDismissible: false);

    final result = await _repo.mergeMangas(
      selected,
      Directory(outputPath),
      outputAsZip: state.mergeOutputAsZip,
      onProgress: (current, total) {
        state.mergeProgress = current;
        state.mergeTotal = total;
        update([mergeProgressId]);
      },
    );
    try {
      await _onMergeCompleted(selected, result);
    } finally {
      _isMerging = false;
    }
  }

  String? _validateMergeName(String name) {
    if (name == '.' ||
        name == '..' ||
        RegExp(r'[\\/:*?"<>|]').hasMatch(name)) {
      return AppStrings.invalidCollectionName;
    }
    final lower = name.toLowerCase();
    if (lower.endsWith('.zip') ||
        lower.endsWith('.cbz') ||
        lower.endsWith('.epub')) {
      return AppStrings.reservedCollectionNameExt;
    }
    return null;
  }

  Future<void> _onMergeCompleted(List<Manga> merged, Result<Manga> result) async {
    final outputManga = result.okValue;
    if (outputManga == null) {
      if (result is Err<Manga>) {
        LogUtil.e(AppStrings.mergeFailed, error: result.error);
      }
      Fluttertoast.showToast(
        msg: result.errMessage ?? AppStrings.mergeFailed,
      );
      // Keep the selection and dialog state so the user can retry.
      update([bodyId, appBarId]);
      _closeMergeProgressDialog();
      return;
    }

    // The product inherits the group being browsed; otherwise it lands in the
    // default group and stays invisible while the user is inside another one.
    var product = outputManga;
    final group = state.currentGridGroup;
    if (group != null && outputManga.groupName != group) {
      final moveResult = await _repo.moveMangasToGroup({outputManga.id}, group);
      if (moveResult is Ok) {
        product = outputManga.copyWith(groupName: group);
      } else {
        // Leaving the product in the default group would hide it from the
        // group view, so fall back to showing the whole directory instead.
        LogUtil.e(AppStrings.moveGroupFailed, error: moveResult.errMessage);
        backFromGridGroup();
      }
    }

    var message = AppStrings.mergeSuccess;
    if (state.mergeDeleteSource) {
      final deleteResult = await _repo.deleteMangas(merged, showToast: false);
      _removeMangasFromLists(deleteResult.deletedIds(merged));
      if (deleteResult is Err) {
        LogUtil.e(AppStrings.batchDeleteMangaFailed, error: deleteResult.error);
        message = AppStrings.mergeSourceDeleteFailed;
      }
    }

    state.mangas.add(product);
    mergeNameController.clear();
    state.selectedMangaIds.clear();
    state.mergeDeleteSource = false;
    state.mergeOutputAsZip = false;
    if (state.isSelectMode) toggleSelectMode();
    _applySort();
    update([appBarId]);
    Fluttertoast.showToast(msg: message);
    _closeMergeProgressDialog();
  }

  void _removeMangasFromLists(Set<MangaId> deleted) {
    state.mangas.removeWhere((m) => deleted.contains(m.id));
    state.searchedMangas.removeWhere((m) => deleted.contains(m.id));
    state.selectedMangaIds.removeAll(deleted);
  }

  void _closeMergeProgressDialog() {
    if (Get.isDialogOpen ?? false) Get.back();
  }

  Widget _buildMergeProgressDialog() {
    return GetBuilder<MangasPageController>(
      id: mergeProgressId,
      builder: (_) => MergeProgressDialog(
        current: state.mergeProgress,
        total: state.mergeTotal,
      ),
    );
  }
}
