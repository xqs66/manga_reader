import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/category_works_args.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:manga_reader/ui/layout/grid/components/manga_grid_card.dart';
import 'package:manga_reader/ui/layout/grid/components/manga_grid_view.dart';
import 'package:manga_reader/ui/layout/grid/grid_layout.dart';
import 'package:manga_reader/ui/layout/list/components/manga_list_tile_card.dart';
import 'package:manga_reader/ui/layout/list/components/manga_list_view.dart';
import 'package:manga_reader/ui/layout/list/components/selected_item_decoration.dart';
import 'package:manga_reader/ui/layout/manga_list_layout/manga_list_layout.dart';
import 'package:manga_reader/ui/pages/metadata/category_works_page_controller.dart';
import 'package:manga_reader/ui/pages/metadata/category_works_page_state.dart';
import 'package:manga_reader/ui/widgets/empty_state.dart';
import 'package:manga_reader/ui/widgets/selection/selection_app_bar.dart';
import 'package:manga_reader/core/enums/sort_mode.dart';

class CategoryWorksPage extends StatelessWidget
    with MangaListLayout<CategoryWorksPageController, CategoryWorksPageState> {
  CategoryWorksPage({super.key}) : _controllerTag = UniqueKey().toString();

  final String _controllerTag;

  @override
  CategoryWorksPageController get controller =>
      Get.isRegistered<CategoryWorksPageController>(tag: _controllerTag)
          ? Get.find<CategoryWorksPageController>(tag: _controllerTag)
          : Get.put(CategoryWorksPageController(), tag: _controllerTag);

  @override
  CategoryWorksPageState get state => controller.state;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CategoryWorksPageController>(
      tag: _controllerTag,
      id: controller.appBarId,
      builder: (_) {
        return Scaffold(
          appBar: state.isSearchMode
              ? buildSearchAppBar()
              : state.isSelectMode
                  ? SelectionAppBar(
                      selectedCount: state.selectedMangaIds.length,
                      onClear: controller.toggleSelectMode,
                      onSelectAll: controller.handleSelectAll,
                      isAllSelected: state.selectedMangaIds.length ==
                              controller.visibleMangas.length &&
                          controller.visibleMangas.isNotEmpty,
                    )
                  : buildNormalAppBar(context),
          body: GetBuilder<CategoryWorksPageController>(
            tag: _controllerTag,
            id: controller.bodyId,
            builder: (_) => state.isSearchMode
                ? buildSearchResults()
                : buildNormalContent(context),
          ),
          bottomNavigationBar: state.isSelectMode
              ? BottomAppBar(
                  child: TextButton(
                    onPressed: controller.editSelectedTags,
                    child: const Text(AppStrings.tags),
                  ),
                )
              : null,
        );
      },
    );
  }

  @override
  PreferredSizeWidget buildNormalAppBar(BuildContext context) {
    return AppBar(
      title: Text(state.title),
      actions: [
        IconButton(
          onPressed: controller.toggleSearchMode,
          icon: const Icon(Icons.search_rounded),
        ),
        IconButton(
          onPressed: () => _showSort(context),
          icon: const Icon(Icons.sort_rounded),
        ),
      ],
    );
  }

  void _showSort(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in [
              (SortMode.title, AppStrings.title),
              (SortMode.lastRead, AppStrings.lastReadTime),
              (SortMode.pageCount, AppStrings.pageCount),
              (SortMode.modifiedTime, AppStrings.modifiedTime),
            ])
              ListTile(
                title: Text(option.$2),
                onTap: () {
                  controller.handleSort(option.$1);
                  Get.back();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget buildNormalContent(BuildContext context) {
    if (state.mangas.isEmpty) {
      return const EmptyState(
        icon: Icons.folder_open_rounded,
        title: AppStrings.noMangaFound,
      );
    }
    return _buildMangas(state.mangas);
  }

  @override
  Widget buildSearchResults() {
    if (state.searchedMangas.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: AppStrings.noSearchResult,
      );
    }
    return _buildMangas(state.searchedMangas);
  }

  Widget _buildMangas(List<Manga> mangas) {
    if (readSetting.bookshelfLayout.value == BookshelfLayout.grid) {
      return MangaGridView(
        mangas: mangas,
        cardBuilder: (context, index, manga, width) => buildGridCard(
          context,
          index,
          manga,
          width,
        ),
      );
    }
    return MangaListView(
      mangas: mangas,
      tileBuilder: (context, index, manga) => buildListTile(context, index, manga),
    );
  }

  @override
  Widget buildGridCard(
    BuildContext context,
    int index,
    Manga manga,
    double cardWidth,
  ) {
    final selected =
        state.isSelectMode && state.selectedMangaIds.contains(manga.id);
    final order = selected ? state.selectionOrderOf(manga.id) : 0;
    return Stack(
      children: [
        MangaGridCard(
          manga: manga,
          width: cardWidth,
          selecting: state.isSelectMode,
          onTap: () => controller.handleMangaTap(manga),
          onLongPress: state.isSelectMode
              ? null
              : () => controller.handleLongPressManga(manga),
          onInfoTap: state.isSelectMode
              ? null
              : () => controller.handleOpenMangaInfo(manga),
          onAuthorTap: manga.metadata?.author == null
              ? null
              : () => Get.toNamed(
                    Routes.categoryWorks,
                    arguments: CategoryWorksArgs(
                      parentPath: controller.parentPath,
                      authorId: manga.metadata!.author!.id,
                      title: manga.metadata!.author!.name,
                    ),
                    preventDuplicates: false,
                  ),
        ),
        if (selected)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: GridLayout.coverHeight(cardWidth),
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: .circular(12),
                  border: Border.all(color: UiConfig.primaryColor, width: 2.5),
                ),
              ),
            ),
          ),
        if (selected)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: UiConfig.primaryColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$order',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget buildListTile(
    BuildContext context,
    int index,
    Manga manga, {
    bool buildCover = true,
  }) {
    final selected =
        state.isSelectMode && state.selectedMangaIds.contains(manga.id);
    return SelectedItemDecoration(
      isSelected: selected,
      child: MangaListTileCard(
        manga: manga,
        buildCover: buildCover,
        selecting: state.isSelectMode,
        onTap: () => controller.handleMangaTap(manga),
        onLongPressed: state.isSelectMode
            ? null
            : () => controller.handleLongPressManga(manga),
      ),
    );
  }
}
