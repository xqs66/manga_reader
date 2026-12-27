import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/ui/layout/manga_list_layout/manga_list_layout.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:manga_reader/ui/widgets/dialogs/common_dialog.dart';
import 'package:manga_reader/ui/widgets/empty_state.dart';
import 'package:manga_reader/ui/layout/grid/components/manga_grid_card.dart';
import 'package:manga_reader/ui/layout/list/components/manga_list_tile_card.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';
import 'package:manga_reader/ui/widgets/path_selector_tile.dart';

import 'merge_mangas_page_controller.dart';
import 'merge_mangas_page_state.dart';

class MergeMangasPage extends StatelessWidget
    with MangaListLayout<MergeMangasPageController, MergeMangasPageState> {
  MergeMangasPage({super.key});

  @override
  final controller = Get.put<MergeMangasPageController>(
    MergeMangasPageController(),
  );

  @override
  MergeMangasPageState get state => controller.state;

  @override
  Widget build(BuildContext context) => buildLayout(context);

  // ── Layout overrides ──

  @override
  Widget buildLayout(BuildContext context) {
    return GetBuilder<MergeMangasPageController>(
      id: controller.appBarId,
      builder: (_) {
        return Scaffold(
          appBar: state.isSearchMode
              ? buildSearchAppBar()
              : buildNormalAppBar(context),
          body: buildBody(context),
          bottomNavigationBar: _buildBottomBar(),
        );
      },
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    return GetBuilder<MergeMangasPageController>(
      id: controller.bodyId,
      builder: (_) {
        if (state.isSearchMode) return buildSearchResults();
        return buildNormalContent(context);
      },
    );
  }

  // ── Abstract method implementations ──

  @override
  PreferredSizeWidget buildNormalAppBar(BuildContext context) {
    return AppBar(
      title: GetBuilder<MergeMangasPageController>(
        id: controller.titleId,
        builder: (_) => Text(
          state.hasSelectedManga
              ? AppStrings.selectedMangaCount(state.selectedMangas.length)
              : AppStrings.mergeMangas,
        ),
      ),
      centerTitle: false,
      actions: [
        GetBuilder<MergeMangasPageController>(
          id: controller.cancelButtonId,
          builder: (_) => state.hasSelectedManga
              ? IconButton(
                  onPressed: controller.cancelSelected,
                  icon: const AppIcon(AppIcons.close),
                )
              : const SizedBox.shrink(),
        ),
        IconButton(
          onPressed: controller.toggleSearchMode,
          icon: const AppIcon(AppIcons.search),
        ),
        IconButton(
          onPressed: controller.toggleLayoutMode,
          icon: AppIcon(
            readSetting.bookshelfLayout.value == BookshelfLayout.grid
                ? AppIcons.list
                : AppIcons.grid,
          ),
          tooltip: readSetting.bookshelfLayout.value == BookshelfLayout.grid
              ? AppStrings.switchToList
              : AppStrings.switchToGrid,
        ),
      ],
    );
  }

  @override
  Widget buildNormalContent(BuildContext context) {
    return Column(
      children: [
        _buildSelectPathsArea(),
        const Divider(height: 1),
        Expanded(child: _buildContentArea()),
      ],
    );
  }

  @override
  Widget buildGridCard(
    BuildContext context,
    int index,
    Manga manga,
    double cardWidth,
  ) {
    return GetBuilder<MergeMangasPageController>(
      id: '${controller.mangaListTileIdPrefix}::${displayMangas.indexOf(manga)}',
      builder: (_) {
        final isSelected = state.selectedMangas.contains(manga);
        final order = state.selectedMangas.indexOf(manga) + 1;
        return Stack(
          children: [
            MangaGridCard(
              manga: manga,
              width: cardWidth,
              onTap: () => controller.toggleMangaSelection(index, manga),
              onLongPress: () =>
                  controller.handleLongPressManga(context, manga),
            ),
            if (isSelected)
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
      },
    );
  }

  @override
  Widget buildListTile(
    BuildContext context,
    int index,
    Manga manga, {
    bool buildCover = true,
  }) {
    return GetBuilder<MergeMangasPageController>(
      id: '${controller.mangaListTileIdPrefix}::$index',
      builder: (_) {
        final isSelected = state.selectedMangas.contains(manga);
        final order = state.selectedMangas.indexOf(manga) + 1;
        return Row(
          children: [
            _buildSelectionIndicator(isSelected, order),
            const SizedBox(width: 8),
            Expanded(
              child: MangaListTileCard(
                key: ValueKey(manga.id),
                manga: manga,
                onTap: () => controller.toggleMangaSelection(index, manga),
                onLongPressed: () =>
                    controller.handleLongPressManga(context, manga),
              ),
            ),
          ],
        );
      },
    );
  }

  // ── Private: path selectors ──

  Widget _buildSelectPathsArea() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: .min,
        children: [
          GetBuilder<MergeMangasPageController>(
            id: controller.selectDirId,
            builder: (_) => PathSelectorTile(
              icon: Icons.folder_open_rounded,
              label: AppStrings.sourceDir,
              path: state.selectedDir?.path,
              hint: AppStrings.selectSourceDirHint,
              isSelected: state.isDirSelected,
              onTap: () => controller.selectDir(),
            ),
          ),
          const SizedBox(height: 8),
          GetBuilder<MergeMangasPageController>(
            id: controller.selectOutputDirId,
            builder: (_) => PathSelectorTile(
              icon: Icons.folder_rounded,
              label: AppStrings.outputDir,
              path: state.outputDir?.path,
              hint: AppStrings.selectOutputDirHint,
              isSelected: state.isOutputDirSelected,
              onTap: () => controller.selectOutputDir(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Private: content area ──

  Widget _buildContentArea() {
    if (!state.isDirSelected) {
      return const EmptyState(
        icon: Icons.folder_rounded,
        title: AppStrings.selectSourceDirFirst,
      );
    }
    if (state.isLoadingMangas) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.mangas.isEmpty) {
      return const EmptyState(
        icon: Icons.auto_stories_rounded,
        title: AppStrings.noMangaInDir,
      );
    }
    if (readSetting.bookshelfLayout.value == BookshelfLayout.grid) {
      return buildMangaGridView();
    }
    return buildMangaListView();
  }

  // ── Private: selection indicator for list mode ──

  Widget _buildSelectionIndicator(bool isSelected, int order) {
    return SizedBox(
      width: 36,
      child: Center(
        child: isSelected
            ? Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: UiConfig.primaryColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$order',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            : Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade400, width: 2),
                ),
              ),
      ),
    );
  }

  // ── Private: bottom bar ──

  Widget _buildBottomBar() {
    return GetBuilder<MergeMangasPageController>(
      id: controller.titleId,
      builder: (_) {
        if (!state.hasSelectedManga) return const SizedBox.shrink();
        return BottomAppBar(
          height: UiConfig.bottomHeightInMergePasge,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.selectedMangaCountUnit(
                      state.selectedMangas.length,
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => Get.dialog(
                    _buildMergeDialog(),
                    barrierDismissible: false,
                  ),
                  icon: const AppIcon(
                    AppIcons.merge,
                    size: 18,
                    color: Colors.white,
                  ),
                  label: const Text(AppStrings.startMerge),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Private: merge dialog ──

  Widget _buildMergeDialog() {
    return GetBuilder<MergeMangasPageController>(
      id: controller.mergeStartDialogId,
      builder: (_) {
        return CommonDialog(
          title: AppStrings.newCollection,
          content: Column(
            crossAxisAlignment: .start,
            mainAxisSize: .min,
            children: [
              TextField(
                autofocus: true,
                controller: state.targetDirNameController,
                decoration: const InputDecoration(
                  hintText: AppStrings.enterCollectionName,
                  border: OutlineInputBorder(),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: controller.handleFillCommonPrefix,
                  child: const Text(AppStrings.fillCommonPrefix),
                ),
              ),
              CheckboxListTile(
                value: state.outputAsZip,
                onChanged: controller.handleToggleOutputAsZip,
                title: const Text(AppStrings.outputAsZip),
                contentPadding: .zero,
                horizontalTitleGap: 0,
                controlAffinity: .leading,
                dense: true,
              ),
              CheckboxListTile(
                value: state.deleteSourceMangas,
                onChanged: controller.handleToggleDeleteSource,
                title: const Text(AppStrings.deleteSourceAfterMerge),
                subtitle: const Text(AppStrings.irreversible),
                contentPadding: .zero,
                horizontalTitleGap: 0,
                controlAffinity: .leading,
                dense: true,
              ),
            ],
          ),
          onConfirm: controller.handleTapStartMerge,
        );
      },
    );
  }
}
