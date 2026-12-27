import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/repository/manga_repository.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_deletion.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/ui/layout/manga_list_layout/manga_list_layout_controller.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:manga_reader/settings/path_setting.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/utils/common_prefix.dart';
import 'package:manga_reader/core/utils/file_util.dart';
import 'package:manga_reader/core/utils/log_util.dart';
import 'package:manga_reader/ui/widgets/dialogs/merge_progress_dialog.dart';
import 'package:manga_reader/ui/widgets/styled_menu.dart';
import 'package:path/path.dart' as p;

import 'merge_mangas_page_state.dart';

class MergeMangasPageController
    extends MangaListLayoutController<MergeMangasPageState> {
  @override
  final state = MergeMangasPageState();

  final listScrollController = ScrollController();

  final String selectDirId = 'selectDirId';
  final String selectOutputDirId = 'selectOutputDirId';
  final String mangaListTileIdPrefix = 'mangaListTile';
  final String titleId = 'titleId';
  final String cancelButtonId = 'cancelButtonId';
  final String mergeStartDialogId = 'mergeStartDialogId';
  final String mergeProgressId = 'mergeProgressId';

  void selectDir() async {
    final dir = await FileUtil.selectDir();
    if (dir != null) {
      state.selectedDir = dir;
      state.selectedMangas.clear();
      state.selectedMangaIndexes.clear();
      await _loadMangaList();
      update([selectDirId, bodyId, titleId]);
    }
  }

  Future<void> _loadMangaList() async {
    state.mangas = [];
    state.isLoadingMangas = true;
    update([bodyId]);
    final all = await localMangaService.getMangasInDir(state.selectedDir!);
    state.mangas = all;
    state.isLoadingMangas = false;
  }

  void selectOutputDir() async {
    final dir = await FileUtil.selectDir();
    if (dir != null) {
      state.outputDir = dir;
      update([selectOutputDirId]);
    }
  }

  void toggleMangaSelection(int index, Manga manga) {
    if (state.selectedMangas.contains(manga)) {
      final idsNeedUpdate = _getSelectedMangaItemIds();
      state.selectedMangas.remove(manga);
      state.selectedMangaIndexes.remove(index);
      update(idsNeedUpdate);
    } else {
      state.selectedMangas.add(manga);
      state.selectedMangaIndexes.add(index);
      update(['$mangaListTileIdPrefix::$index']);
    }
    update([titleId, cancelButtonId, appBarId]);
  }

  void handleLongPressManga(BuildContext context, Manga manga) {
    StyledActionSheet.show(
      context: context,
      actions: [
        StyledAction(
          label: AppStrings.copyMangaName,
          onPressed: () => FileUtil.copyMangaName(manga.title),
        ),
      ],
    );
  }

  void cancelSelected() {
    final idsNeedUpdate = _getSelectedMangaItemIds();
    state.selectedMangas.clear();
    state.selectedMangaIndexes.clear();
    update([...idsNeedUpdate, titleId, cancelButtonId, appBarId]);
  }

  List<String> _getSelectedMangaItemIds() {
    return state.selectedMangaIndexes
        .map((i) => '$mangaListTileIdPrefix::$i')
        .toList();
  }

  Future<void> handleTapStartMerge() async {
    if (state.selectedDir == null || state.outputDir == null) {
      Fluttertoast.showToast(msg: AppStrings.selectDirFirst);
      return;
    }
    if (state.targetDirNameController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: AppStrings.enterCollectionNameShort);
      return;
    }
    final targetName = state.targetDirNameController.text.trim();
    final outputPath = p.join(state.outputDir!.path, targetName);
    final finalPath = state.outputAsZip ? '$outputPath.zip' : outputPath;
    if (Directory(finalPath).existsSync() || File(finalPath).existsSync()) {
      Fluttertoast.showToast(msg: AppStrings.targetExists);
      return;
    }
    // ZIP output is built in [outputPath] first and deleted afterwards, so an
    // existing directory there must be rejected as well.
    if (Directory(outputPath).existsSync() || File(outputPath).existsSync()) {
      Fluttertoast.showToast(msg: AppStrings.targetExists);
      return;
    }
    if (state.selectedMangas.isEmpty) {
      Fluttertoast.showToast(msg: AppStrings.selectMangasToMerge);
      Get.back();
      return;
    }

    state.isMerging = true;
    state.mergeProgress = 0;
    state.mergeTotal = 0;
    Get.back();
    Get.dialog(_buildMergeProgressDialog(), barrierDismissible: false);

    final mangas = state.selectedMangas;
    try {
      final result = await Get.find<MangaRepository>().mergeMangas(
        mangas,
        Directory(outputPath),
        outputAsZip: state.outputAsZip,
        onProgress: (current, total) {
          state.mergeProgress = current;
          state.mergeTotal = total;
          update([mergeProgressId]);
        },
      );
      if (result is Err<Manga>) {
        LogUtil.e(AppStrings.mergeFailed, error: result.error);
        Fluttertoast.showToast(msg: result.message);
        await _onMergeCompleted(mangas, null);
        return;
      }
      await _onMergeCompleted(mangas, result.okValue);
    } catch (e) {
      LogUtil.e(AppStrings.mergeFailed, error: e);
      Fluttertoast.showToast(msg: AppStrings.mergeFailed);
      await _onMergeCompleted(mangas, null);
    }
  }

  Future<void> _onMergeCompleted(
    List<Manga> selectedMangas,
    Manga? outputManga,
  ) async {
    if (outputManga != null) {
      var message = AppStrings.mergeSuccess;
      if (state.deleteSourceMangas) {
        // Await so source deletion (files + DB rows) finishes before the
        // dialog closes; otherwise a killed process could leave sources behind.
        final deleted = await Get.find<MangaRepository>().deleteMangas(
          selectedMangas,
          showToast: false,
        );
        final deletedIds = deleted.deletedIds(selectedMangas);
        if (deleted is Err) message = AppStrings.mergeSourceDeleteFailed;
        localMangaService.settingPath2Mangas[state.selectedDir?.path]
            ?.removeWhere((m) => deletedIds.contains(m.id));
        state.mangas.removeWhere((m) => deletedIds.contains(m.id));
      }
      Fluttertoast.showToast(msg: message);
      if (pathSetting.paths.contains(state.outputDir?.path)) {
        localMangaService.settingPath2Mangas[state.outputDir?.path]
          ?..add(outputManga)
          ..sort((a, b) => FileUtil.naturalCompare(a.title, b.title));
      }
      state.hasMerged = true;
    }
    state.isMerging = false;
    state.targetDirNameController.clear();
    state.selectedMangaIndexes.clear();
    state.selectedMangas.clear();
    update([bodyId, titleId, cancelButtonId, appBarId]);
    if (Get.isDialogOpen ?? false) Get.back();
  }

  void handleFillCommonPrefix() {
    final prefix = commonPrefix(
      state.selectedMangas.map((manga) => manga.title),
    );
    state.targetDirNameController.value = TextEditingValue(
      text: prefix,
      selection: TextSelection.collapsed(offset: prefix.length),
    );
  }

  void handleToggleDeleteSource(bool? value) {
    state.deleteSourceMangas = value ?? false;
    update([mergeStartDialogId]);
  }

  void handleToggleOutputAsZip(bool? value) {
    state.outputAsZip = value ?? false;
    update([mergeStartDialogId]);
  }

  Widget _buildMergeProgressDialog() {
    return GetBuilder<MergeMangasPageController>(
      id: mergeProgressId,
      builder: (_) => MergeProgressDialog(
        current: state.mergeProgress,
        total: state.mergeTotal,
      ),
    );
  }
}
