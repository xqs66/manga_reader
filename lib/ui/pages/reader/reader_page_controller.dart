import 'dart:async';
import 'dart:io';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/manga_repository.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/ui/pages/mangas/mangas_page_controller.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/mixin/scroll_handler.dart';
import 'package:manga_reader/core/utils/log_util.dart';
import 'package:manga_reader/ui/pages/reader/reader_page_state.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:manga_reader/ui/pages/more/settings/read/read_settings_page.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:manga_reader/ui/widgets/manga_info_sheet.dart';

class ReaderPageController extends GetxController {
  final state = ReaderPageState();
  final String pageId = 'pageId';
  final String imageListId = 'imageListId';
  final String pageListId = 'pageListId';
  final String topMenuId = 'topMenuId';
  final String bottomRightInfoId = 'bottomRightInfoId';
  final String bottomMenuId = 'bottomMenuId';
  final String loadingImagesId = 'loadingImagesId';

  Worker? _immersiveModeListener;
  Worker? _readingModeListener;
  bool _exiting = false;
  bool loadFailed = false;
  Timer? _saveTimer;
  Timer? _timeTimer;
  Timer? _pageTurnGuard;
  ScrollWrapperState? scrollState;
  late final FocusNode _focusNode;
  String _batteryLevel = '--';
  final _battery = Battery();

  /// True while the bottom slider is being dragged, so [_positionListener]
  /// does not override the slider-set index mid-drag.
  bool _isSliderDragging = false;

  String get currentTime {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  String get batteryLevel => _batteryLevel;

  String get pageIndicator {
    if (state.readInfo.pageCount == 0) return '0/0';
    if (!_isDoublePage) {
      return '${state.currentIndex + 1}/${state.readInfo.pageCount}';
    }
    final left = state.currentIndex;
    final right = rightOfSpread(currentSpread);
    if (right == null) return '${left + 1}/${state.readInfo.pageCount}';
    return '${left + 1}-${right + 1}/${state.readInfo.pageCount}';
  }

  Future<void> _updateBattery() async {
    try {
      _batteryLevel = '${await _battery.batteryLevel}';
    } catch (_) {
      _batteryLevel = '--';
    }
  }

  @override
  void onInit() {
    super.onInit();
    _focusNode = FocusNode();
  }

  @override
  void onReady() {
    super.onReady();
    if (_exiting) return;
    LogUtil.i('Reader opened: ${state.readInfo.mangaInfo.title}', tag: 'READER');

    applyEnableImmersive();

    _focusNode.requestFocus();

    _updateBattery();
    _timeTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _updateBattery();
      update([bottomRightInfoId]);
    });

    _immersiveModeListener = ever(readSetting.enableImmersiveMode, (value) {
      applyEnableImmersive();
    });

    _readingModeListener = ever(readSetting.readingMode, (mode) {
      if (_exiting) return;
      state.changeReadingMode(mode);
      update([pageId]);
    });

    state.itemPositionsListener.itemPositions.addListener(_positionListener);

    scrollThumbnailToCurrent();
    _loadImagesIfNeeded();
  }

  Future<void> _loadImagesIfNeeded() async {
    if (state.readInfo.images.isNotEmpty) return;
    try {
      final manga = state.readInfo.mangaInfo;
      final repo = state.readInfo.repo ?? Get.find<MangaRepository>();
      final images = await repo.getMangaImagesAsync(manga);
      if (_exiting) return;
      loadFailed = images.isEmpty;
      state.readInfo.images = images;
      if (images.isNotEmpty && images.length != state.readInfo.pageCount) {
        state.readInfo.pageCount = images.length;
        state.readInfo.mangaInfo = manga.copyWith(pageCount: images.length);
        state.imageContainerSizes.length = images.length;
        state.currentIndex = state.currentIndex.clamp(0, images.length - 1);
        state.changeReadingMode(readSetting.readingMode.value);
        update([pageId]);
      }
    } catch (e) {
      if (_exiting) return;
      loadFailed = true;
      LogUtil.e('Failed to load images for reader', error: e);
    }
    update([loadingImagesId, imageListId, pageListId, bottomMenuId]);
  }

  bool get _isDoublePage => readSetting.readingMode.value.isDoublePage;

  int get itemCount => _isDoublePage ? spreadCount : state.readInfo.pageCount;

  int get spreadCount {
    final n = state.readInfo.pageCount;
    if (n <= 1) return 1;
    return 1 + ((n - 1) / 2).ceil();
  }

  /// Spread index → left page index.
  int leftOfSpread(int spread) {
    if (spread == 0) return 0;
    return 1 + (spread - 1) * 2;
  }

  /// Spread index → right page index, or null if single.
  int? rightOfSpread(int spread) {
    if (spread == 0) return null;
    final r = 1 + (spread - 1) * 2 + 1;
    return r < state.readInfo.pageCount ? r : null;
  }

  /// Current page index → current spread index.
  int get currentSpread {
    final idx = state.currentIndex;
    if (idx == 0) return 0;
    return 1 + (idx - 1) ~/ 2;
  }

  void goToNextPage() {
    if (_pageTurnGuard?.isActive ?? false) return;
    if (_isDoublePage) {
      final nextSpread = currentSpread + 1;
      if (nextSpread >= spreadCount) return;
      _pageTurnGuard = Timer(const Duration(milliseconds: 350), () {});
      _navigateToSpread(nextSpread);
    } else {
      final next = state.currentIndex + 1;
      if (next >= state.readInfo.pageCount) return;
      _pageTurnGuard = Timer(const Duration(milliseconds: 350), () {});
      _navigateTo(next);
    }
  }

  void goToPreviousPage() {
    if (_pageTurnGuard?.isActive ?? false) return;
    if (_isDoublePage) {
      final prevSpread = currentSpread - 1;
      if (prevSpread < 0) return;
      _pageTurnGuard = Timer(const Duration(milliseconds: 350), () {});
      _navigateToSpread(prevSpread);
    } else {
      final prev = state.currentIndex - 1;
      if (prev < 0) return;
      _pageTurnGuard = Timer(const Duration(milliseconds: 350), () {});
      _navigateTo(prev);
    }
  }

  void _navigateToSpread(int spread) {
    if (!state.pageController.hasClients) return;
    if (state.isMenuOpen) toggleMenuOpen();
    state.pageController.animateToPage(
      spread,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void handleTapLeft() {
    if ((scrollState?.isScrolling ?? false)) return;
    final isRTL = readSetting.readingMode.value.isRTL;
    isRTL ? goToNextPage() : goToPreviousPage();
  }

  void handleTapRight() {
    if ((scrollState?.isScrolling ?? false)) return;
    final isRTL = readSetting.readingMode.value.isRTL;
    isRTL ? goToPreviousPage() : goToNextPage();
  }

  void _navigateTo(int index) {
    if (state.isMenuOpen) toggleMenuOpen();
    if (readSetting.readingMode.value == ReadingMode.strip) {
      if (!state.itemScrollController.isAttached) return;
      state.itemScrollController.scrollTo(
        index: index,
        duration: const Duration(milliseconds: 300),
      );
      state.currentIndex = index;
      _updateCachesSync(index);
      scrollThumbnailToCurrent();
      update([bottomMenuId, bottomRightInfoId]);
      _debouncedSaveProgress();
    } else {
      if (!state.pageController.hasClients) return;
      state.pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  FocusNode get focusNode => _focusNode;

  KeyEventResult handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    try {
      final handled = switch (event.logicalKey) {
        LogicalKeyboardKey.arrowLeft => _act(goToPreviousPage),
        LogicalKeyboardKey.arrowRight => _act(goToNextPage),
        LogicalKeyboardKey.arrowUp => _act(goToPreviousPage),
        LogicalKeyboardKey.arrowDown => _act(goToNextPage),
        LogicalKeyboardKey.audioVolumeUp   => _actVol(goToPreviousPage),
        LogicalKeyboardKey.audioVolumeDown => _actVol(goToNextPage),
        _ => false,
      };
      return handled ? KeyEventResult.handled : KeyEventResult.ignored;
    } catch (e) {
      LogUtil.e('Key event error', error: e);
      return KeyEventResult.ignored;
    }
  }

  bool _act(VoidCallback action) {
    action();
    return true;
  }

  bool _actVol(VoidCallback action) {
    if (!readSetting.enableVolumeKeyNavigation.value) return false;
    action();
    return true;
  }

  void handleMouseWheel(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      event.scrollDelta.dy > 0 ? goToPreviousPage() : goToNextPage();
    }
  }

  // A popped route stays mounted during its exit animation. Restore the bars
  // and publish the final progress before the bookshelf refreshes.
  void exitReader() {
    if (_exiting) return;
    _exiting = true;
    _immersiveModeListener?.dispose();
    _readingModeListener?.dispose();
    _showSystemBars();
    _saveTimer?.cancel();
    _timeTimer?.cancel();
    _pageTurnGuard?.cancel();
    state.itemPositionsListener.itemPositions.removeListener(_positionListener);
    persistToDb();
  }

  @override
  void onClose() {
    exitReader();
    LogUtil.i('Reader closed: ${state.readInfo.mangaInfo.title}', tag: 'READER');
    _focusNode.dispose();
    state.thumbnailScrollController.dispose();
    state.pageController.dispose();
    state.photoViewController.dispose();
    super.onClose();
  }

  void _updateCachesSync(int page) {
    final manga = state.readInfo.mangaInfo;
    final updated = manga.copyWith(
      lastReadPage: page,
      lastReadTime: DateTime.now(),
    );
    state.readInfo.mangaInfo = updated;

    // Skip local cache update for remote mangas
    if (state.readInfo.repo != null) return;

    final parentPath = Directory(updated.path).parent.path;
    final list = localMangaService.settingPath2Mangas[parentPath];
    if (list != null) {
      final i = list.indexWhere((m) => m.id == updated.id);
      if (i != -1) list[i] = updated;
    }
  }

  void persistToDb() {
    _saveTimer?.cancel();
    if (state.readInfo.images.isEmpty) return;
    _updateCachesSync(state.currentIndex);
    final manga = state.readInfo.mangaInfo;
    // For remote mangas push progress to the server via the active repo;
    // otherwise fall back to the locally-registered repository.
    (state.readInfo.repo ?? Get.find<MangaRepository>()).updateMangaReadProgress(
      manga.id,
      manga.lastReadPage,
    );
  }

  void _debouncedSaveProgress() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), persistToDb);
  }

  void applyEnableImmersive() {
    if (_exiting) return;
    if (readSetting.enableImmersiveMode.value) {
      SystemChrome.setEnabledSystemUIMode(.immersiveSticky);
    } else {
      _showSystemBars();
    }
  }

  void _showSystemBars() {
    // On Android edgeToEdge can change only the insets, leaving the
    // immersive flags set. Send both requests in order on the same channel.
    SystemChrome.setEnabledSystemUIMode(.manual, overlays: SystemUiOverlay.values);
    SystemChrome.setEnabledSystemUIMode(.edgeToEdge);
  }

  void _positionListener() {
    if (_isSliderDragging || readSetting.readingMode.value != ReadingMode.strip) return;
    final index = getCurrentIndex();

    if (index == null) return;

    if (index != state.currentIndex) {
      state.currentIndex = index;
      _updateCachesSync(index);
      scrollThumbnailToCurrent();
      update([bottomMenuId, bottomRightInfoId]);
      _debouncedSaveProgress();
    }
  }

  void scrollThumbnailToCurrent() {
    final controller = state.thumbnailScrollController;
    if (!controller.hasClients) return;
    final itemWidth =
        UiConfig.thumbnailStripWidth + 6; // 3px margin on each side
    final targetCenter = state.currentIndex * itemWidth + itemWidth / 2;
    final offset =
        targetCenter - Get.width / 2 + 8; // 8px ListView left padding
    controller.animateTo(
      offset.clamp(0.0, controller.position.maxScrollExtent),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  void toggleMenuOpen() {
    if ((scrollState?.isScrolling ?? false)) return;
    state.isMenuOpen = !state.isMenuOpen;
    update([topMenuId, bottomMenuId, bottomRightInfoId]);
  }

  void handleJumpToPage(int index) {
    if (_exiting || index < 0 || index >= state.readInfo.pageCount) return;
    if (readSetting.readingMode.value == ReadingMode.strip) {
      handleSlideEnd((index + 1).toDouble());
    } else {
      final target = _isDoublePage ? currentSpreadByPage(index) : index;
      if (!state.pageController.hasClients) return;
      state.pageController.jumpToPage(target);
    }
    update([bottomMenuId, bottomRightInfoId]);
  }

  /// Page index → spread index (for thumbnail jumps).
  int currentSpreadByPage(int pageIndex) {
    if (pageIndex == 0) return 0;
    return 1 + (pageIndex - 1) ~/ 2;
  }

  void handlePageChanged(int spreadIndex) {
    if (_exiting) return;
    state.currentIndex = _isDoublePage ? leftOfSpread(spreadIndex) : spreadIndex;
    _updateCachesSync(state.currentIndex);
    scrollThumbnailToCurrent();
    update([bottomMenuId, bottomRightInfoId]);
    _debouncedSaveProgress();
  }

  void handleSliderChanged(double value) {
    _isSliderDragging = true;
    state.currentIndex = value.toInt() - 1;
    update([bottomMenuId]);
  }

  void handleSliderChangeEnd(double value) {
    _isSliderDragging = false;
    handleJumpToPage(value.toInt() - 1);
  }

  void handleOpenSettings() {
    showModalBottomSheet(
      context: Get.overlayContext!,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: const ClipRRect(
          borderRadius: .only(topLeft: .circular(16), topRight: .circular(16)),
          child: ReadSettingsPage(isBottomSheet: true),
        ),
      ),
    );
    toggleMenuOpen();
  }

  Future<Result<Manga>> renameManga(String name) async {
    final info = state.readInfo;
    if (info.repo != null) {
      return Err(AppStrings.remoteUnsupported(AppStrings.renameManga));
    }
    if (_exiting || info.images.isEmpty) return const Err(AppStrings.renameBusy);

    final repo = Get.find<MangaRepository>();
    if (_saveTimer?.isActive ?? false) {
      _saveTimer!.cancel();
      await repo.updateMangaReadProgress(info.mangaInfo.id, state.currentIndex);
    }
    final result = await repo.renameManga(info.mangaInfo, name, info.images);
    if (result is Err<RenamedManga>) return Err(result.message, result.error);
    final renamed = result.okValue!;
    info.mangaInfo = renamed.manga;
    info.images = renamed.images;
    if (!_exiting) update([pageId]);
    return Ok(renamed.manga);
  }

  void handleOpenMangaInfo() {
    showModalBottomSheet(
      context: Get.overlayContext!,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ClipRRect(
          borderRadius: const .only(
            topLeft: .circular(16),
            topRight: .circular(16),
          ),
          child: MangaInfoSheet(
            manga: state.readInfo.mangaInfo,
            readOnly: state.readInfo.repo != null,
            onRename: renameManga,
          ),
        ),
      ),
    );
    toggleMenuOpen();
  }

  void onLoadCompleteCallBack(
    int index,
    ExtendedImageState state,
    Size displayResionSize,
  ) {
    if (_exiting || index >= this.state.imageContainerSizes.length ||
        state.extendedImageInfo == null ||
        this.state.imageContainerSizes[index] != null) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_exiting || index >= this.state.imageContainerSizes.length) return;
      final fittedSize = applyBoxFit(
        .fitWidth,
        Size(
          state.extendedImageInfo!.image.width.toDouble(),
          state.extendedImageInfo!.image.height.toDouble(),
        ),
        displayResionSize,
      );
      this.state.imageContainerSizes[index] = fittedSize.destination;
      update(['{ReadPageImage::$index}']);
      if (_isDoublePage) {
        update(['spread_${currentSpreadByPage(index)}']);
      }
    });
  }

  void handleSlideEnd(double value) {
    if (!state.itemScrollController.isAttached) return;
    final index = value.toInt() - 1;
    state.itemScrollController.jumpTo(index: index);
    state.currentIndex = index;
    _isSliderDragging = false;
    _updateCachesSync(index);
    scrollThumbnailToCurrent();
    update([bottomMenuId, bottomRightInfoId]);
    _debouncedSaveProgress();
  }

  int? getCurrentIndex() {
    final itemPositions = state.itemPositionsListener.itemPositions.value;
    final sortedPositions = itemPositions.toList()
      ..sort((a, b) => a.index - b.index);

    if (sortedPositions.firstOrNull == null ||
        sortedPositions.lastOrNull == null) {
      return null;
    }
    final lastPosition = sortedPositions.lastOrNull;
    final isAtEnd =
        lastPosition?.index == state.readInfo.pageCount - 1 &&
        lastPosition!.itemTrailingEdge <= 1;

    return isAtEnd
        ? state.readInfo.pageCount - 1
        : sortedPositions.firstOrNull!.index;
  }

  Future<void> handleDeleteImage(int index) async {
    return Get.dialog(
      barrierDismissible: true,
      AlertDialog(
        title: const Text(AppStrings.deleteImage),
        content: Text(localMangaService.isZipFile(state.readInfo.mangaInfo.path)
            ? AppStrings.confirmDeleteZipImage
            : AppStrings.confirmDeleteImage),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () async {
              await deleteImage(index);
              Get.back();
            },
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );
  }

  Future<void> deleteImage(int index) async {
    if (state.readInfo.repo != null || state.readInfo.images.length <= 1) return;
    final image = state.readInfo.images[index];
    final readingManga = state.readInfo.mangaInfo;
    final booksController = Get.find<MangasPageController>();
    final parentPath = Directory(readingManga.path).parent.path;
    final mangaList = localMangaService.settingPath2Mangas[parentPath];
    if (mangaList == null) return;

    if (localMangaService.isZipFile(readingManga.path)) {
      try {
        final entryName = image.archiveEntryName;
        if (entryName == null) return;
        await localMangaService.deleteImageFromZip(
          File(readingManga.path),
          entryName,
        );
      } catch (_) {
        return;
      }
    } else {
      final repo = Get.find<MangaRepository>();
      final result = await repo.deleteImage(image);
      if (result is Err) {
        Fluttertoast.showToast(msg: AppStrings.deleteFailed);
        return;
      }
    }

    // Re-scan the manga so cover/pageCount reflect the deletion. For ZIP/CBZ,
    // deleteImageFromZip clears the extracted temp cache, so a fresh scan
    // regenerates a valid cover at the new first-image path.
    final loadResult = await Get.find<MangaRepository>()
        .tryLoadManga(Directory(readingManga.path));
    final afterManga = loadResult.okValue;
    if (afterManga == null || afterManga.pageCount >= state.readInfo.pageCount) return;
    final images = await Get.find<MangaRepository>().getMangaImagesAsync(afterManga);
    if (images.isEmpty) return;
    final page = state.currentIndex - (index < state.currentIndex ? 1 : 0);
    state.currentIndex = page.clamp(0, images.length - 1);
    final updatedManga = afterManga.copyWith(lastReadPage: state.currentIndex, pageCount: images.length);
    final indexOfReadingManga = mangaList.indexWhere((m) => m.id == readingManga.id);
    if (indexOfReadingManga != -1) mangaList[indexOfReadingManga] = updatedManga;
    state.readInfo.mangaInfo = updatedManga;
    state.readInfo.pageCount = updatedManga.pageCount;
    state.readInfo.images = images;
    state.imageContainerSizes
      ..clear()
      ..length = images.length;

    // Notify by manga id (cards subscribe with 'Manga::<mangaId>') and by bodyId
    // so the grid/list rebuilds with the refreshed cover; pageListId so the
    // gallery itemCount reflects the new page count.
    booksController.update([
      '${booksController.mangaIdPrefix}::${updatedManga.id}',
      booksController.bodyId,
    ]);
    if (_exiting) return;
    state.changeReadingMode(readSetting.readingMode.value);
    persistToDb();
    update([pageId]);
  }
}
