import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';
import 'package:manga_reader/ui/widgets/empty_state.dart';
import 'package:manga_reader/ui/layout/grid/components/manga_grid_view.dart';
import 'package:manga_reader/ui/layout/list/components/manga_list_view.dart';
import 'manga_list_layout_controller.dart';
import 'manga_list_layout_state.dart';

mixin MangaListLayout<C extends MangaListLayoutController,
    S extends MangaListLayoutState> on Widget {
  C get controller;
  S get state;

  Widget buildSearchBox() {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return TextField(
          autofocus: true,
          controller: state.searchTextController,
          onChanged: (_) => controller.handleSearch(),
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: AppStrings.searchHint,
            hintStyle: const TextStyle(color: Color(0xFF536471), fontSize: 14),
            filled: true,
            fillColor: isDark ? const Color(0xFF22303C) : const Color(0xFFEFF3F4),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            border: OutlineInputBorder(
              borderRadius: .circular(999),
              borderSide: BorderSide.none,
            ),
            suffixIcon: state.searchTextController.text.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      state.searchTextController.clear();
                      controller.handleSearch();
                    },
                    icon: const AppIcon(AppIcons.close, size: 16),
                  )
                : null,
            isDense: true,
          ),
        );
      },
    );
  }

  PreferredSizeWidget buildSearchAppBar() {
    return AppBar(
      leading: IconButton(
        onPressed: controller.toggleSearchMode,
        icon: const AppIcon(AppIcons.back),
      ),
      title: buildSearchBox(),
    );
  }

  List<Manga> get displayMangas =>
      state.isSearchMode ? state.searchedMangas : state.mangas;

  Widget buildSearchResults() {
    if (state.searchedMangas.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: AppStrings.noSearchResult,
      );
    }
    if (readSetting.bookshelfLayout.value == BookshelfLayout.grid) {
      return buildMangaGridView();
    }
    return buildMangaListView();
  }

  Widget buildMangaGridView() {
    return MangaGridView(
      mangas: displayMangas,
      cardBuilder: buildGridCard,
    );
  }

  Widget buildMangaListView() {
    return MangaListView(
      mangas: displayMangas,
      tileBuilder: buildListTile,
    );
  }

  Widget buildBody(BuildContext context) {
    return GetBuilder<C>(
      id: controller.bodyId,
      builder: (_) {
        if (state.isSearchMode) return buildSearchResults();
        return buildNormalContent(context);
      },
    );
  }

  Widget buildLayout(BuildContext context) {
    return GetBuilder<C>(
      id: controller.appBarId,
      builder: (_) {
        return Scaffold(
          appBar: state.isSearchMode
              ? buildSearchAppBar()
              : buildNormalAppBar(context),
          body: buildBody(context),
        );
      },
    );
  }

  PreferredSizeWidget buildNormalAppBar(BuildContext context);
  Widget buildNormalContent(BuildContext context);

  Widget buildGridCard(
    BuildContext context,
    int index,
    Manga manga,
    double cardWidth,
  );

  Widget buildListTile(BuildContext context, int index, Manga manga,
      {bool buildCover = true});
}
