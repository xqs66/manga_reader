import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/constants/constants.dart';
import 'package:manga_reader/core/extensions/string_ext.dart';
import 'package:manga_reader/core/extensions/text_ext.dart';
import 'package:manga_reader/core/utils/file_util.dart';
import 'package:manga_reader/core/mixin/scroll_handler.dart';
import 'package:manga_reader/models/discovered_server.dart';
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
import 'package:manga_reader/settings/path_setting.dart';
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
  MangasPage({super.key});

  @override
  final controller = Get.put(MangasPageController(), permanent: true);

  @override
  MangasPageState get state => controller.state;

  @override
  State<MangasPage> createState() => _MangasPageState();

  @override
  Widget buildLayout(BuildContext context) {
    return GetBuilder<MangasPageController>(
      id: controller.appBarId,
      builder: (_) {
        // System back on the bookshelf tab walks back one navigation level:
        // search → selection → grid group → subdirectory → root. Only at the
        // root does the default pop (exit app) go through.
        return PopScope(
          canPop: controller.isShelfHome &&
              !state.isSearchMode &&
              !state.isSelectMode &&
              state.currentGridGroup == null,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (state.isSearchMode) {
              controller.toggleSearchMode();
            } else if (state.isSelectMode) {
              controller.toggleSelectMode();
            } else if (state.currentGridGroup != null) {
              controller.backFromGridGroup();
            } else if (!controller.isShelfHome) {
              controller.backToRoot();
            }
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
    final ink = Theme.of(context).colorScheme.onSurface;
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: 64,
      titleSpacing: controller.isShelfHome ? 20 : 0,
      leading: controller.isShelfHome
          ? null
          : IconButton(
              onPressed: controller.backToRoot,
              icon: const AppIcon(AppIcons.back),
            ),
      title: Row(
        mainAxisSize: .min,
        children: [
          if (state.isRemotePath) ...[
            const Icon(Icons.language_rounded, size: 18),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              controller.isShelfHome
                  ? AppStrings.bookshelf
                  : state.currentPath?.displayPath() ?? AppStrings.bookshelf,
              overflow: .ellipsis,
              style: UiConfig.rootTitleStyle.copyWith(color: ink),
            ),
          ),
        ],
      ),
      centerTitle: false,
      actions: [
        if (!state.isAtRoot) ...[
          GetBuilder<MangasPageController>(
            id: controller.normalAppBarActionsId,
            builder: (_) => IconButton(
              onPressed: controller.toggleSearchMode,
              icon: const AppIcon(AppIcons.search),
            ),
          ),
          GetBuilder<MangasPageController>(
            id: controller.normalAppBarActionsId,
            builder: (_) => IconButton(
              onPressed: () => SortSheet.show(context, controller),
              icon: const AppIcon(AppIcons.sort),
              tooltip: AppStrings.sort,
            ),
          ),
        ],
        GetBuilder<MangasPageController>(
          id: controller.normalAppBarActionsId,
          builder: (_) => _buildPopMenu(),
        ),
      ],
    );
  }

  @override
  Widget buildNormalContent(BuildContext context) {
    if (state.isAtRoot) return _buildRootContent(context);
    return Column(
      children: [
        _buildGroupBar(context),
        _buildFilterChips(context),
        Expanded(
          child: controller.mangasForCurrentGrid.isEmpty
              ? _buildEmptyContent()
              : _buildMangas(),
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
      id: '${controller.mangaIdPrefix}::${manga.id}',
      builder: (_) {
        final current = _mangaById(manga);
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
      id: '${controller.mangaIdPrefix}::${manga.id}',
      builder: (_) {
        final current = _mangaById(manga);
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
      id: controller.refreshProgressId,
      builder: (_) {
        if (!state.isRefreshing) return const SizedBox.shrink();
        return const LinearProgressIndicator(minHeight: 3);
      },
    );
  }

  Widget _buildEmptyContent() {
    return const EmptyState(
      icon: Icons.folder_open_rounded,
      title: AppStrings.noMangaFound,
      subtitle: AppStrings.noMangaFoundSubtitle,
    );
  }

  Widget _buildRootContent(BuildContext context) {
    final localPaths = pathSetting.paths;
    final servers = state.connectedServers;
    final hasLocal = localPaths.isNotEmpty;
    final hasLan = servers.isNotEmpty;
    final isEmpty = !hasLocal && !hasLan;

    if (isEmpty) {
      return Column(
        children: [
          const Expanded(child: EmptyState(
            icon: Icons.wifi_find_rounded,
            title: AppStrings.bookshelfEmpty,
            subtitle: AppStrings.bookshelfEmptySubtitle,
          )),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            child: _buildAddServerButton(),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
      children: [
        if (hasLocal) ...[
          _buildSectionHeader(AppStrings.categoryBrowse),
          _buildCategoryEntries(context),
          _buildSectionHeader(AppStrings.local),
          ...localPaths.map((path) => _buildLocalPathCard(context, path)),
        ],
        if (hasLan) ...[
          _buildSectionHeader(AppStrings.lan),
          ...servers.map((s) => _buildServerCard(context, s)),
        ],
        const SizedBox(height: 18),
        _buildAddServerButton(),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 18, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: UiConfig.mute,
          letterSpacing: 1.6,
        ),
      ),
    );
  }

  Color _softFill(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? UiConfig.primarySoftDark
          : UiConfig.primarySoft;

  Widget _buildLocalPathCard(BuildContext context, String path) {
    return InkWell(
      onTap: () => controller.enterMangaDir(path),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _softFill(context),
                borderRadius: .circular(12),
              ),
              child: const Center(
                child: AppIcon(
                  AppIcons.folder,
                  color: UiConfig.primaryColor,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                path.displayPath(),
                maxLines: 2,
                overflow: .ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            const Text('›', style: TextStyle(fontSize: 18, color: UiConfig.mute)),
          ],
        ),
      ),
    );
  }

  Widget _buildServerCard(BuildContext context, DiscoveredServer server) {
    final connected = server.isConnected;
    return InkWell(
      onTap: connected ? () => controller.onServerTap(server) : null,
      onLongPress: () => _showServerActions(server),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _softFill(context),
                borderRadius: .circular(12),
              ),
              child: Center(
                child: AppIcon(
                  AppIcons.computer,
                  color: connected ? UiConfig.primaryColor : UiConfig.mute,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    server.displayName,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    connected
                        ? '${server.host}:${server.port}'
                        : AppStrings.serverSubtitle(server.host, server.port),
                    style: const TextStyle(fontSize: 12, color: UiConfig.mute),
                  ),
                ],
              ),
            ),
            if (!connected)
              TextButton(
                onPressed: () => controller.tryConnectServer(server),
                child: const Text(AppStrings.connect),
              )
            else
              const Text('›', style: TextStyle(fontSize: 18, color: UiConfig.mute)),
          ],
        ),
      ),
    );
  }

  void _showServerActions(DiscoveredServer server) {
    StyledActionSheet.show(
      context: Get.context!,
      title: server.displayName,
      actions: [
        StyledAction(
          label: AppStrings.deleteServer,
          isDestructive: true,
          onPressed: () => _confirmDeleteServer(server),
        ),
      ],
    );
  }

  void _confirmDeleteServer(DiscoveredServer server) {
    Get.dialog(CommonDialog(
      title: AppStrings.deleteServer,
      content: Text(AppStrings.confirmDeleteServer(server.displayName)),
      onConfirm: () {
        controller.removeConnectedServer(server);
        Get.back();
      },
    ));
  }

  Widget _buildAddServerButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => controller.openAddServer(),
        style: OutlinedButton.styleFrom(
          foregroundColor: UiConfig.primaryColor,
          side: const BorderSide(color: UiConfig.primaryColor),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        child: const Text(AppStrings.addServer),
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
    return ScrollWrapper.scrollbar(
      scrollController: controller.listScrollController,
      useDelayedStart: true,
      onStateChanged: () => controller.update([controller.bodyId]),
      builder: (context, handler) => MangaListView(
        mangas: displayMangas,
        scrollController: controller.listScrollController,
        tileBuilder: (context, index, manga) {
          final buildCover =
              !(handler.isScrolling && handler.currentVelocity.abs() > 500);
          return buildListTile(context, index, manga,
              buildCover: buildCover);
        },
      ),
    );
  }

  // ── Manga/group display ──

  Widget _buildCategoryEntries(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildCategoryCard(
            context,
            title: AppStrings.authors,
            subtitle: AppStrings.authorCountLabel(state.authorCount),
            onTap: () => Get.toNamed(Routes.authors),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildCategoryCard(
            context,
            title: AppStrings.tags,
            subtitle: AppStrings.tagCountLabel(state.tagCount),
            onTap: () => Get.toNamed(Routes.tags),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: .circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: .circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: UiConfig.mute, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupBar(BuildContext context) {
    final singleLocalHome = controller.isShelfHome && !controller.showsSourcePicker;
    return SizedBox(
      height: 44,
      child: Row(
        crossAxisAlignment: .start,
        children: [
          if (singleLocalHome)
            _buildGroupBarAction(
              label: AppStrings.category,
              padding: const .fromLTRB(8, 2, 4, 0),
              onPressed: () => _showCategoryMenu(context),
            ),
          Expanded(child: _buildGroupChips(context, hasLeadingAction: singleLocalHome)),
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
                Get.toNamed(Routes.authors);
              },
            ),
            ListTile(
              title: const Text(AppStrings.browseByTag),
              trailing: const Text('›'),
              onTap: () {
                Get.back();
                Get.toNamed(Routes.tags);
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

  Widget _buildMangas() {
    final mangas = controller.mangasForCurrentGrid;
    return readSetting.bookshelfLayout.value == BookshelfLayout.grid
        ? MangaGridView(mangas: mangas, cardBuilder: buildGridCard)
        : ScrollWrapper.scrollbar(
            scrollController: controller.listScrollController,
            useDelayedStart: true,
            onStateChanged: () => controller.update([controller.bodyId]),
            builder: (context, handler) => MangaListView(
              mangas: mangas,
              scrollController: controller.listScrollController,
              tileBuilder: (context, index, manga) {
                final buildCover =
                    !(handler.isScrolling &&
                        handler.currentVelocity.abs() > 500);
                return buildListTile(context, index, manga,
                    buildCover: buildCover);
              },
            ),
          );
  }

  Manga _mangaById(Manga manga) {
    for (final item in state.mangas) {
      if (item.id == manga.id) return item;
    }
    return manga;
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
                      authorId: manga.metadata!.author!.id,
                      title: manga.metadata!.author!.name,
                    ),
                  ),
          onTap: () => isSelect
              ? controller.handleSelectManga(manga)
              : controller.handleMangaCardTap(manga),
          onLongPress:
              isSelect ? null : () => controller.handleLongPressManga(manga),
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

  StyledPopupMenu<String> _buildPopMenu() {
    final isRemote = state.isRemotePath;
    return StyledPopupMenu<String>(
      items: [
        if (!state.isAtRoot && !isRemote)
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
        if (!state.isAtRoot)
          StyledPopupItem(
            value: 'continue_last',
            label: AppStrings.continueFromLastRead,
            onSelected: (_) => controller.openLastReadManga(),
          ),
        if (!state.isAtRoot)
          StyledPopupItem(
            value: 'random',
            label: AppStrings.openRandomManga,
            onSelected: (_) => controller.openRandomManga(),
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
                const SizedBox(height: 8),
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
