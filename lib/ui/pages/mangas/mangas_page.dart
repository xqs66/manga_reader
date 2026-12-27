import 'dart:ui';

import 'package:flutter/cupertino.dart' show CupertinoScrollbar;
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/constants/constants.dart';
import 'package:manga_reader/core/repository/manga_repository.dart';
import 'package:manga_reader/core/extensions/text_ext.dart';
import 'package:manga_reader/core/utils/file_util.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/category_works_args.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/ui/widgets/sheets/filter_sheet.dart';
import 'package:manga_reader/ui/layout/grid/components/manga_grid_view.dart';
import 'package:manga_reader/ui/layout/grid/grid_layout.dart';
import 'package:manga_reader/ui/layout/manga_list_layout/manga_list_layout.dart';
import 'package:manga_reader/ui/layout/list/components/manga_list_view.dart';
import 'package:manga_reader/ui/pages/mangas/mangas_page_controller.dart';
import 'package:manga_reader/ui/pages/mangas/mangas_page_state.dart';
import 'package:manga_reader/routes/app_route_observer.dart';
import 'package:manga_reader/ui/pages/mangas/components/shelf_sheets.dart';
import 'package:manga_reader/ui/pages/more/manage/add_directory.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';
import 'package:manga_reader/ui/widgets/dialogs/common_dialog.dart';
import 'package:manga_reader/ui/widgets/dialogs/select_dialog.dart';
import 'package:manga_reader/ui/widgets/empty_state.dart';
import 'package:manga_reader/ui/layout/grid/components/manga_grid_card.dart';
import 'package:manga_reader/ui/layout/list/components/manga_list_tile_card.dart';
import 'package:manga_reader/ui/layout/list/components/selected_item_decoration.dart';
import 'package:manga_reader/ui/widgets/selection/selection_app_bar.dart';
import 'package:manga_reader/ui/widgets/sort_sheet.dart';
import 'package:manga_reader/ui/widgets/styled_menu.dart';

class MangasPage extends StatefulWidget
    with MangaListLayout<MangasPageController, MangasPageState> {
  MangasPage({super.key})
      : _tag = null,
        controller = Get.put(MangasPageController(), permanent: true);

  MangasPage.remote(({String path, MangaRepository repo}) args, {super.key})
      : _tag = _remoteTag,
        controller = Get.put(
          MangasPageController(repo: args.repo, remotePath: args.path),
          tag: _remoteTag,
        );

  static const _remoteTag = 'lanBookshelf';
  final String? _tag;

  @override
  final MangasPageController controller;

  @override
  MangasPageState get state => controller.state;

  @override
  State<MangasPage> createState() => _MangasPageState();

  @override
  Widget buildLayout(BuildContext context) {
    return GetBuilder<MangasPageController>(
      tag: _tag,
      id: controller.appBarId,
      builder: (_) {
        return PopScope(
          canPop: controller.canPopShelf,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) controller.handleShelfBack();
          },
          child: Scaffold(
            appBar: state.isSearchMode
                ? buildSearchAppBar()
                : state.isSelectMode
                ? _buildSelectModeAppbar()
                : buildNormalAppBar(context),
            body: _buildWrappedBody(context),
            bottomNavigationBar: _buildBottomBar(),
          ),
        );
      },
    );
  }

  @override
  PreferredSizeWidget buildNormalAppBar(BuildContext context) {
    final switchable = controller.canSwitchDirectory;
    final title = Row(
      mainAxisSize: .min,
      children: [
        if (state.isRemotePath) ...[
          const Icon(Icons.computer_rounded, size: 18),
          const SizedBox(width: 6),
        ] else if (switchable) ...[
          const AppIcon(AppIcons.folder, size: 20, color: UiConfig.primaryColor),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            controller.shelfTitle,
            maxLines: 1,
            overflow: .ellipsis,
            style: UiConfig.rootTitleStyle.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        if (switchable) const Icon(Icons.expand_more_rounded),
      ],
    );
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: 64,
      titleSpacing: state.isRemotePath ? 0 : 20,
      leading: state.isRemotePath
          ? BackButton(onPressed: controller.handleShelfBack)
          : null,
      title: switchable
          ? Tooltip(
              message: AppStrings.switchDirectory,
              child: InkWell(
                borderRadius: .circular(10),
                onTap: () => showDirectorySheet(context, controller),
                child: SizedBox(height: 48, child: title),
              ),
            )
          : title,
      centerTitle: false,
      actions: [
        if (state.currentPath != null && !state.loadingDirectory) ...[
          IconButton(
            onPressed: controller.toggleSearchMode,
            icon: const AppIcon(AppIcons.search),
          ),
          IconButton(
            onPressed: () => SortSheet.show(context, controller),
            icon: const AppIcon(AppIcons.sort),
            tooltip: AppStrings.sort,
          ),
          _buildPopMenu(context),
        ],
      ],
    );
  }

  @override
  Widget buildNormalContent(BuildContext context) {
    if (state.loadingDirectory) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.currentPath == null) return _buildSetup(context);
    final mangas = controller.mangasForCurrentGrid;
    return Column(
      key: ValueKey(state.currentPath),
      children: [
        _buildGroupBar(context),
        _buildFilterChips(context),
        Expanded(
          child: mangas.isEmpty ? _buildEmptyContent() : _buildMangas(mangas),
        ),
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
    return GetBuilder<MangasPageController>(
      tag: _tag,
      id: '${controller.mangaIdPrefix}::${manga.id}',
      builder: (_) {
        final current = controller.currentManga(manga);
        final selected =
            state.isSelectMode && state.selectedMangaIds.contains(current.id);
        final order = selected ? state.selectionOrderOf(current.id) : 0;
        return _buildSelectableGridCard(current, cardWidth, selected, order);
      },
    );
  }

  @override
  Widget buildListTile(BuildContext context, int index, Manga manga,
      {bool buildCover = true}) {
    return GetBuilder<MangasPageController>(
      tag: _tag,
      id: '${controller.mangaIdPrefix}::${manga.id}',
      builder: (_) {
        final current = controller.currentManga(manga);
        final isSelected =
            state.isSelectMode && state.selectedMangaIds.contains(current.id);
        final order = isSelected ? state.selectionOrderOf(current.id) : 0;
        final tile = SelectedItemDecoration(
          isSelected: isSelected,
          child: _buildListTileCard(current, index, buildCover: buildCover),
        );
        if (!state.isSelectMode) return tile;
        return Row(
          children: [
            _buildSelectionIndicator(isSelected, order),
            const SizedBox(width: 8),
            Expanded(child: tile),
          ],
        );
      },
    );
  }

  // ── Body ──

  Widget _buildWrappedBody(BuildContext context) {
    return GetBuilder<MangasPageController>(
      tag: _tag,
      id: controller.bodyId,
      builder: (_) {
        return Column(
          children: [
            _buildRefreshIndicator(),
            Expanded(
              child: state.isSearchMode
                  ? buildSearchResults()
                  : buildNormalContent(context),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRefreshIndicator() {
    return GetBuilder<MangasPageController>(
      tag: _tag,
      id: controller.refreshProgressId,
      builder: (_) {
        if (!state.isRefreshing) return const SizedBox.shrink();
        return const LinearProgressIndicator(minHeight: 3);
      },
    );
  }

  Widget _buildEmptyContent() {
    if (!state.filter.isEmpty) {
      return EmptyState(
        icon: Icons.filter_alt_off_outlined,
        title: AppStrings.noFilteredWorks,
        action: TextButton(onPressed: controller.clearFilter, child: const Text(AppStrings.clear)),
      );
    }
    return EmptyState(
      icon: Icons.folder_open_rounded,
      title: state.currentGridGroup != null ? AppStrings.emptyGroup : AppStrings.noMangaFoundSubtitle,
    );
  }

  Widget _buildSetup(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: EmptyState(
          icon: Icons.collections_bookmark_outlined,
          title: AppStrings.bookshelfEmpty,
          subtitle: AppStrings.bookshelfEmptySubtitle,
          action: Column(
            mainAxisSize: .min,
            children: [
              FilledButton.icon(
                onPressed: pickMangaDirectory,
                icon: const Icon(Icons.create_new_folder_outlined),
                label: const Text(AppStrings.addPath),
              ),
              TextButton.icon(
                onPressed: () => showLanSheet(context, controller),
                icon: const Icon(Icons.computer_rounded),
                label: const Text(AppStrings.lanBookshelf),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget buildSearchResults() {
    if (state.searchedMangas.isEmpty) {
      return const EmptyState(icon: Icons.search_off_rounded, title: AppStrings.noSearchResult);
    }
    if (readSetting.bookshelfLayout.value == BookshelfLayout.grid) {
      return buildMangaGridView();
    }
    return _buildList(displayMangas);
  }

  // ── Manga/group display ──

  Widget _buildGroupBar(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        crossAxisAlignment: .start,
        children: [
          if (!state.isRemotePath)
            _buildGroupBarAction(
              label: AppStrings.category,
              padding: const .fromLTRB(8, 2, 4, 0),
              onPressed: () => _showCategoryMenu(context),
            ),
          Expanded(child: _buildGroupChips(context, hasLeadingAction: !state.isRemotePath)),
          if (!state.isRemotePath)
            _buildGroupBarAction(
              label: AppStrings.filter,
              padding: const .fromLTRB(4, 2, 8, 0),
              onPressed: () => FilterSheet.show(
                mangas: state.mangas,
                groupName: state.currentGridGroup,
                initial: state.filter,
                onApply: controller.applyFilter,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGroupBarAction({
    required String label,
    required EdgeInsets padding,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: padding,
      child: SizedBox(
        height: 28,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 28),
            maximumSize: const Size(double.infinity, 28),
            padding: const .symmetric(horizontal: 8),
            tapTargetSize: .shrinkWrap,
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: .w700,
              height: 1,
              leadingDistribution: .even,
            ),
          ),
        ),
      ),
    );
  }

  void _showCategoryMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text(AppStrings.browseByAuthor),
              trailing: const Text('›'),
              onTap: () {
                Get.back();
                Get.toNamed(Routes.authors, arguments: state.currentPath);
              },
            ),
            ListTile(
              title: const Text(AppStrings.browseByTag),
              trailing: const Text('›'),
              onTap: () {
                Get.back();
                Get.toNamed(Routes.tags, arguments: state.currentPath);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    if (state.filter.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (state.filter.unidentifiedAuthor)
                  InputChip(
                    label: const Text(AppStrings.unidentifiedAuthor),
                    onDeleted: controller.removeAuthorFilter,
                  ),
                if (state.filter.authorId != null)
                  InputChip(
                    label: Text(controller.authorNameOf(state.filter.authorId!)),
                    onDeleted: controller.removeAuthorFilter,
                  ),
                for (final tagId in state.filter.tagIds)
                  InputChip(
                    label: Text(controller.tagNameOf(tagId)),
                    onDeleted: () => controller.removeTagFilter(tagId),
                  ),
              ],
            ),
          ),
          TextButton(onPressed: controller.clearFilter, child: const Text(AppStrings.clear)),
        ],
      ),
    );
  }

  Widget _buildGroupChips(BuildContext context, {required bool hasLeadingAction}) {
    final names = [AppStrings.allWorks, ...state.groups];
    final active = state.currentGridGroup ?? AppStrings.allWorks;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: .horizontal,
        padding: .fromLTRB(
          hasLeadingAction ? 4 : 16,
          2,
          state.isRemotePath ? 16 : 4,
          14,
        ),
        itemCount: names.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final name = names[index];
          final selected = name == active;
          return GestureDetector(
            onTap: () {
              if (name == AppStrings.allWorks) {
                controller.backFromGridGroup();
              } else {
                controller.enterGridGroup(name);
              }
            },
            onLongPress: name == AppStrings.allWorks ||
                    name == Constants.defaultGroupName ||
                    state.isRemotePath
                ? null
                : () => _showGroupChipActions(name),
            child: Container(
              height: 28,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: selected ? UiConfig.primaryColor : Theme.of(context).scaffoldBackgroundColor,
                borderRadius: .circular(999),
                border: Border.all(
                  color: selected
                      ? UiConfig.primaryColor
                      : Theme.of(context).dividerColor,
                ),
              ),
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  leadingDistribution: TextLeadingDistribution.even,
                  color: selected
                      ? Colors.white
                      : (Theme.of(context).brightness == Brightness.dark
                          ? UiConfig.muteDark
                          : UiConfig.mute),
                ),
                strutStyle: const StrutStyle(
                  fontSize: 13,
                  height: 1,
                  leading: 0,
                  forceStrutHeight: true,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showGroupChipActions(String groupName) {
    StyledActionSheet.show(
      context: Get.context!,
      title: groupName,
      actions: [
        StyledAction(
          label: AppStrings.rename,
          onPressed: () => Get.dialog(_buildRenameGroupDialog(groupName)),
        ),
        StyledAction(
          label: AppStrings.delete,
          isDestructive: true,
          onPressed: () => Get.dialog(_buildDeleteGroupDialog(groupName)),
        ),
      ],
    );
  }

  Widget _buildRenameGroupDialog(String oldName) {
    final tc = TextEditingController(text: oldName);
    return CommonDialog(
      title: AppStrings.renameGroup,
      content: TextField(
        autofocus: true,
        controller: tc,
        decoration: const InputDecoration(hintText: AppStrings.enterNewName),
      ),
      onConfirm: () {
        controller.handleRenameGroup(oldName, tc.text.trim());
        Get.back();
      },
    );
  }

  Widget _buildMangas(List<Manga> mangas) {
    return readSetting.bookshelfLayout.value == BookshelfLayout.grid
        ? MangaGridView(mangas: mangas, cardBuilder: buildGridCard)
        : _buildList(mangas);
  }

  Widget _buildList(List<Manga> mangas) {
    return CupertinoScrollbar(
      controller: controller.listScrollController,
      child: MangaListView(
        mangas: mangas,
        scrollController: controller.listScrollController,
        tileBuilder: buildListTile,
      ),
    );
  }

  // ── Card / tile builders ──

  Widget _buildListTileCard(Manga manga, int index, {bool buildCover = true}) {
    return MangaListTileCard(
      key: ValueKey(manga.id),
      buildCover: buildCover,
      manga: manga,
      selecting: state.isSelectMode,
      onAuthorTap: state.isRemotePath || manga.metadata?.author == null
          ? null
          : () => Get.toNamed(
                Routes.categoryWorks,
                arguments: CategoryWorksArgs(
                  parentPath: state.currentPath,
                  authorId: manga.metadata!.author!.id,
                  title: manga.metadata!.author!.name,
                ),
              ),
      onTagTap: state.isRemotePath
          ? null
          : (tag) => controller.filterByTag(tag),
      onTap: () => state.isSelectMode
          ? controller.handleSelectManga(manga)
          : controller.handleMangaCardTap(manga),
      onLongPressed: () =>
          state.isSelectMode ? null : controller.handleLongPressManga(manga),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => FileUtil.copyMangaName(manga.title),
            icon: Icons.copy_rounded,
            label: AppStrings.copy,
          ),
          if (!state.isRemotePath)
            SlidableAction(
              onPressed: (_) => Get.dialog(_buildDeleteMangaDialog(manga)),
              foregroundColor: Colors.red,
              icon: Icons.delete_rounded,
              label: AppStrings.delete,
            ),
        ],
      ),
    );
  }

  Widget _buildSelectableGridCard(
    Manga manga,
    double cardWidth,
    bool selected,
    int order,
  ) {
    final isSelect = state.isSelectMode;
    return Stack(
      children: [
        MangaGridCard(
          manga: manga,
          width: cardWidth,
          selecting: isSelect,
          onAuthorTap: state.isRemotePath || manga.metadata?.author == null
              ? null
              : () => Get.toNamed(
                    Routes.categoryWorks,
                    arguments: CategoryWorksArgs(
                      parentPath: state.currentPath,
                      authorId: manga.metadata!.author!.id,
                      title: manga.metadata!.author!.name,
                    ),
                  ),
          onTap: () => isSelect
              ? controller.handleSelectManga(manga)
              : controller.handleMangaCardTap(manga),
          onLongPress:
              isSelect ? null : () => controller.handleLongPressManga(manga),
          onInfoTap:
              isSelect ? null : () => controller.handleOpenMangaInfo(manga),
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

  // ── App bar ──

  StyledPopupMenu<String> _buildPopMenu(BuildContext context) {
    final isRemote = state.isRemotePath;
    return StyledPopupMenu<String>(
      items: [
        if (!isRemote)
          StyledPopupItem(
            value: 'new_group',
            label: AppStrings.createGroup,
            onSelected: (_) => Get.dialog(_buildNewGroupDialog()),
          ),
        StyledPopupItem(
          value: 'toggle_layout',
          label: readSetting.bookshelfLayout.value == BookshelfLayout.list
              ? AppStrings.switchToGrid
              : AppStrings.switchToList,
          onSelected: (_) => controller.toggleLayoutMode(),
        ),
        StyledPopupItem(
          value: 'continue_last',
          label: AppStrings.continueFromLastRead,
          onSelected: (_) => controller.openLastReadManga(),
        ),
        StyledPopupItem(
          value: 'random',
          label: AppStrings.openRandomManga,
          onSelected: (_) => controller.openRandomManga(),
        ),
        if (!isRemote)
          StyledPopupItem(
            value: 'lan',
            label: AppStrings.lanBookshelf,
            onSelected: (_) => showLanSheet(context, controller),
          ),
        if (!isRemote)
          StyledPopupItem(
            value: 'refresh',
            label: AppStrings.refresh,
            onSelected: (_) => controller.refreshMangas(),
          ),
      ],
      child: const Padding(
        padding: EdgeInsets.only(left: 6, right: 16),
        child: AppIcon(AppIcons.more),
      ),
    );
  }

  PreferredSizeWidget _buildSelectModeAppbar() {
    final list = controller.visibleMangas;
    return SelectionAppBar(
      selectedCount: state.selectedMangaIds.length,
      onClear: controller.toggleSelectMode,
      onSelectAll: controller.handleSelectAll,
      isAllSelected:
          state.selectedMangaIds.length == list.length && list.isNotEmpty,
    );
  }

  // ── Bottom bar ──

  Widget _buildBottomBar() {
    return GetBuilder<MangasPageController>(
      tag: _tag,
      id: controller.bodyId,
      builder: (_) {
        if (!state.isSelectMode) return const SizedBox.shrink();
        final view = PlatformDispatcher.instance.views.first;
        final bottomInset = view.padding.bottom / view.devicePixelRatio;
        final isRemote = state.isRemotePath;
        return BottomAppBar(
          height: UiConfig.bottomBarHeight + bottomInset,
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Row(
            mainAxisAlignment: .spaceEvenly,
            children: [
              if (!isRemote)
                _buildBottomAction(
                  icon: Icons.drive_file_move_rounded,
                  label: AppStrings.move,
                  onPressed: () {
                    if (state.selectedMangaIds.isEmpty) {
                      Fluttertoast.showToast(msg: AppStrings.selectMangaFirst);
                      return;
                    }
                    Get.dialog(_buildMoveGroupDialog());
                  },
                ),
              if (!isRemote)
                _buildBottomAction(
                  icon: Icons.sell_outlined,
                  label: AppStrings.tags,
                  onPressed: controller.editSelectedTags,
                ),
              if (!isRemote)
                _buildBottomAction(
                  icon: Icons.merge_rounded,
                  label: AppStrings.merge,
                  onPressed: () {
                    if (state.selectedMangaIds.isEmpty) {
                      Fluttertoast.showToast(msg: AppStrings.selectMangaFirst);
                      return;
                    }
                    controller.prepareMergeDialog();
                    Get.dialog(_buildMergeSelectedDialog());
                  },
                ),
              if (!isRemote)
                _buildBottomAction(
                  icon: Icons.delete_rounded,
                  label: AppStrings.delete,
                  color: Colors.red,
                  onPressed: () {
                    if (state.selectedMangaIds.isEmpty) {
                      Fluttertoast.showToast(msg: AppStrings.selectMangaFirst);
                      return;
                    }
                    Get.dialog(_buildDeleteMangasDialog());
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomAction({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color? color,
  }) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: color),
      label: Text(label, style: TextStyle(color: color)),
    );
  }

  // ── Dialogs ──

  Widget _buildNewGroupDialog() {
    final tc = TextEditingController();
    return CommonDialog(
      title: AppStrings.createGroup,
      content: TextField(
        autofocus: true,
        controller: tc,
        decoration: const InputDecoration(hintText: AppStrings.enterGroupName),
      ),
      onConfirm: () => controller.handleAddGroup(tc.text.trim()),
    );
  }

  Widget _buildMoveGroupDialog() {
    return SelectDialog(
      title: AppStrings.moveToGroup,
      items: state.groups,
      onConfirm: (i) => controller.handleMoveMangasToGroup(state.groups[i]),
    );
  }

  Widget _buildDeleteMangaDialog(Manga manga) {
    return CommonDialog(
      title: AppStrings.deleteManga,
      content: Text(AppStrings.confirmDeleteManga(manga.title)),
      onConfirm: () => controller.handleDeleteManga(manga),
    );
  }

  Widget _buildDeleteMangasDialog() {
    return CommonDialog(
      title: AppStrings.batchDelete,
      content: Text(
          AppStrings.confirmDeleteSelected(state.selectedMangaIds.length)),
      onConfirm: controller.handleDeleteMangas,
    );
  }

  Widget _buildMergeSelectedDialog() {
    return GetBuilder<MangasPageController>(
      tag: _tag,
      id: controller.mergeDialogId,
      builder: (_) {
        return CommonDialog(
          title: AppStrings.mergeToCollection,
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                TextField(
                  autofocus: true,
                  controller: controller.mergeNameController,
                  decoration: const InputDecoration(
                    hintText: AppStrings.enterCollectionName,
                    border: OutlineInputBorder(),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: controller.handleFillMergeCommonPrefix,
                    child: const Text(AppStrings.fillCommonPrefix),
                  ),
                ),
                CheckboxListTile(
                  value: state.mergeOutputAsZip,
                  onChanged: controller.handleToggleMergeOutputAsZip,
                  title: const Text(AppStrings.outputAsZip),
                  contentPadding: .zero,
                  horizontalTitleGap: 0,
                  controlAffinity: .leading,
                  dense: true,
                ),
                CheckboxListTile(
                  value: state.mergeDeleteSource,
                  onChanged: controller.handleToggleMergeDeleteSource,
                  title: const Text(AppStrings.deleteSourceAfterMerge),
                  subtitle: const Text(AppStrings.irreversible),
                  contentPadding: .zero,
                  horizontalTitleGap: 0,
                  controlAffinity: .leading,
                  dense: true,
                ),
              ],
            ),
          ),
          onConfirm: controller.handleMergeSelected,
        );
      },
    );
  }

  Widget _buildDeleteGroupDialog(String groupName) {
    return GetBuilder<MangasPageController>(
      tag: _tag,
      id: controller.deleteGroupDialogId,
      builder: (_) {
        return CommonDialog(
          title: AppStrings.deleteGroupConfirm(groupName),
          content: Column(
            crossAxisAlignment: .start,
            mainAxisSize: .min,
            children: [
              const Text(AppStrings.groupMangasActionHint).size(15),
              const SizedBox(height: 8),
              CheckboxListTile(
                value: state.toDefaultGroupOnceDelete,
                onChanged: (v) =>
                    controller.handleChangeDeleteGroupOption(v ?? false),
                title: const Text(AppStrings.moveToDefaultGroup),
                contentPadding: .zero,
                horizontalTitleGap: 0,
                controlAffinity: .leading,
                dense: true,
              ),
              CheckboxListTile(
                value: state.deleteOnceGroupDeleted,
                onChanged: (v) =>
                    controller.handleChangeDeleteGroupOption(!(v ?? false)),
                title: const Text(AppStrings.alsoDeleteMangasInGroup),
                subtitle: const Text(AppStrings.irreversible),
                contentPadding: .zero,
                horizontalTitleGap: 0,
                controlAffinity: .leading,
                dense: true,
              ),
            ],
          ),
          onConfirm: () => controller.handleDeleteGroup(groupName),
        );
      },
    );
  }
}

class _MangasPageState extends State<MangasPage> with RouteAware {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute);
  }

  @override
  void didPopNext() => widget.controller.handlePopNext();

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.buildLayout(context);
}
