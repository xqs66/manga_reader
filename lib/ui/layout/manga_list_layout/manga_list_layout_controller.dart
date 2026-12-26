import 'dart:async';

import 'package:get/get.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'manga_list_layout_state.dart';

abstract class MangaListLayoutController<S extends MangaListLayoutState>
    extends GetxController {
  S get state;

  String get appBarId => 'appBarId';
  String get bodyId => 'bodyId';

  Timer? _searchDebounceTimer;

  void toggleSearchMode() {
    state.isSearchMode = !state.isSearchMode;
    if (!state.isSearchMode) {
      state.searchTextController.clear();
      state.searchedMangas.clear();
    } else {
      state.searchedMangas.assignAll(state.mangas);
    }
    update([appBarId, bodyId]);
  }

  void handleSearch() {
    update([appBarId]);
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(const Duration(milliseconds: 300), () {
      _applySearchFilter();
      update([bodyId]);
    });
  }

  /// Re-derives [MangaListLayoutState.searchedMangas] from the current keyword.
  ///
  /// Callers that reorder or add/remove [MangaListLayoutState.mangas] while
  /// search mode is active use this to keep the visible results in sync.
  void refreshSearchResults() {
    if (!state.isSearchMode) return;
    _applySearchFilter();
  }

  void _applySearchFilter() {
    final kw = state.searchTextController.text.trim().toLowerCase();
    if (kw.isEmpty) {
      state.searchedMangas.assignAll(state.mangas);
    } else {
      state.searchedMangas.assignAll(
        state.mangas.where((m) => m.title.toLowerCase().contains(kw)).toList(),
      );
    }
  }

  void toggleLayoutMode() {
    final next = readSetting.bookshelfLayout.value == BookshelfLayout.list
        ? BookshelfLayout.grid
        : BookshelfLayout.list;
    readSetting.saveBookshelfLayout(next);
    update([bodyId, appBarId]);
  }

  @override
  void onClose() {
    _searchDebounceTimer?.cancel();
    super.onClose();
  }
}
