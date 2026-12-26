import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:photo_view/photo_view.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'package:manga_reader/models/read_info.dart';

class ReaderPageState {
  final itemScrollController = ItemScrollController();

  final ItemPositionsListener itemPositionsListener =
      ItemPositionsListener.create();

  final thumbnailScrollController = ScrollController();

  late PageController pageController;

  final List<File> images = [];

  final photoViewController = PhotoViewController();

  final ReadInfo readInfo = Get.arguments;

  late final List<Size?> imageContainerSizes;

  bool isMenuOpen = false;

  late int currentIndex;

  double? _lastLayoutWidth;

  ReaderPageState() {
    currentIndex = readInfo.pageCount > 0
        ? readInfo.lastReadIndex.clamp(0, readInfo.pageCount - 1)
        : 0;
    pageController = _createPageController(readSetting.readingMode.value);
    imageContainerSizes = List.generate(readInfo.pageCount, (_) => null);
  }

  void changeReadingMode(ReadingMode mode) {
    final previous = pageController;
    pageController = _createPageController(mode);
    WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
  }

  PageController _createPageController(ReadingMode mode) {
    var page = currentIndex;
    if (mode.isDoublePage && page > 0) {
      page = 1 + (page - 1) ~/ 2;
      currentIndex = 1 + (page - 1) * 2;
    }
    return PageController(initialPage: page, keepPage: false);
  }

  /// Call when layout width changes (e.g. orientation change).
  /// Clears cached image sizes so they recalculate for the new width.
  void onLayoutWidthChanged(double newWidth) {
    if (_lastLayoutWidth != null && _lastLayoutWidth != newWidth) {
      for (var i = 0; i < imageContainerSizes.length; i++) {
        imageContainerSizes[i] = null;
      }
    }
    _lastLayoutWidth = newWidth;
  }
}
