import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/extensions/string_ext.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';
import 'package:manga_reader/ui/widgets/empty_state.dart';
import 'package:manga_reader/ui/layout/list/components/manga_list_tile_card.dart';
import 'package:manga_reader/ui/widgets/path_selector_tile.dart';
import 'package:manga_reader/ui/widgets/progress_view.dart';
import 'package:manga_reader/ui/layout/list/components/selected_item_decoration.dart';
import 'package:manga_reader/ui/widgets/selection/selection_bottom_bar.dart';

import 'archive_mangas_controller.dart';

class ArchiveMangasPage extends StatefulWidget {
  const ArchiveMangasPage({super.key});

  @override
  State<ArchiveMangasPage> createState() => _ArchiveMangasPageState();
}

class _ArchiveMangasPageState extends State<ArchiveMangasPage> {
  final _controller = Get.put(ArchiveMangasController());
  final _state = Get.find<ArchiveMangasController>().state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: GetBuilder<ArchiveMangasController>(
        id: _controller.bodyId,
        builder: (_) => Column(
          children: [
            _buildSelectArea(),
            const Divider(height: 1),
            Expanded(child: _buildContentArea()),
          ],
        ),
      ),
      bottomNavigationBar: GetBuilder<ArchiveMangasController>(
        id: _controller.titleId,
        builder: (_) {
          if (!_state.hasSelection || _state.isWorking) return const SizedBox.shrink();
          return SelectionBottomBar(
            selectedCount: _state.selectedMangas.length,
            itemLabel: AppStrings.countUnit,
            actions: [
              SelectionAction(
                icon: Icons.archive_rounded,
                label: AppStrings.startArchive,
                onPressed: _showConfirmDialog,
              ),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final hasSelection = _state.hasSelection;
    return AppBar(
      title: GetBuilder<ArchiveMangasController>(
        id: _controller.titleId,
        builder: (_) => Text(hasSelection
            ? AppStrings.selectedMangaCount(_state.selectedMangas.length)
            : AppStrings.archiveMangas),
      ),
      centerTitle: false,
      leading: hasSelection
          ? IconButton(onPressed: _controller.clearSelection, icon: const AppIcon(AppIcons.close))
          : null,
    );
  }

  Widget _buildSelectArea() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: PathSelectorTile(
        icon: Icons.folder_open_rounded,
        path: _state.selectedDir?.path,
        hint: AppStrings.selectSourceDirHint,
        isSelected: _state.isDirSelected,
        onTap: () => _controller.selectDir(),
      ),
    );
  }

  Widget _buildContentArea() {
    if (!_state.isDirSelected) {
      return const EmptyState(
        icon: Icons.folder_rounded,
        title: AppStrings.selectSourceDirFirst,
      );
    }
    if (_state.isLoadingMangas) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_state.isWorking) {
      return Center(child: ProgressView(current: _state.progress, total: _state.total));
    }
    if (_state.mangas.isEmpty) {
      return const EmptyState(
        icon: Icons.auto_stories_rounded,
        title: AppStrings.noMangaToArchive,
      );
    }
    return ListView.builder(
      controller: _state.scrollController,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
      itemCount: _state.mangas.length,
      itemBuilder: (_, index) {
        final manga = _state.mangas[index];
        return GetBuilder<ArchiveMangasController>(
          id: '${_controller.mangaItemIdPrefix}::${manga.id}',
          builder: (_) {
            final isSelected = _state.selectedMangas.contains(manga);
            return SelectedItemDecoration(
              isSelected: isSelected,
              child: MangaListTileCard(
                key: ValueKey(manga.id),
                manga: manga,
                onTap: () => _controller.toggleSelection(manga),
              ),
            );
          },
        );
      },
    );
  }

  void _showConfirmDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: .circular(16)),
        title: const Text(AppStrings.confirmArchive),
        content: Column(
          crossAxisAlignment: .start,
          mainAxisSize: .min,
          children: [
            Text(AppStrings.confirmArchiveContent(_state.selectedMangas.length)),
            const SizedBox(height: 8),
            Text(_state.selectedDir!.path.displayPath(), style: const TextStyle(fontSize: 13, color: Color(0xFF616161))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(AppStrings.cancel)),
          FilledButton(onPressed: () {
            Navigator.pop(ctx);
            _controller.startArchive();
          }, child: const Text(AppStrings.confirmArchive)),
        ],
      ),
    );
  }
}
