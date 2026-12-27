import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/ui/layout/list/list_layout.dart';

class MangaListView extends ListLayout {
  final List<Manga> mangas;
  final Widget Function(BuildContext context, int index, Manga manga)
  tileBuilder;

  const MangaListView({
    super.key,
    required this.mangas,
    required this.tileBuilder,
    super.scrollController,
  });

  // Resolving the system fallback for every distinct CJK paragraph can
  // retain large amounts of native memory on Android. Register it once.
  static final _androidStyle = _loadAndroidStyle();

  static Future<TextStyle> _loadAndroidStyle() async {
    const family = 'MangaListCJK';
    try {
      final file = File('/system/fonts/NotoSansCJK-Regular.ttc');
      await ui.loadFontFromList(await file.readAsBytes(), fontFamily: family);
      return const TextStyle(fontFamilyFallback: [family]);
    } on Exception {
      // Android vendors may use a different font or restrict file access.
      return const TextStyle();
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = super.build(context);
    if (!Platform.isAndroid) return list;
    return FutureBuilder<TextStyle>(
      future: _androidStyle,
      builder: (_, snapshot) => DefaultTextStyle.merge(
        style: snapshot.data ?? const TextStyle(),
        child: list,
      ),
    );
  }

  // The cover is taller than the title, two compact tag rows and footer.
  // Larger accessibility fonts can exceed that space, so let those rows grow.
  @override
  double? itemExtentFor(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(15) <= 15
      ? UiConfig.mangaListItemExtent
      : null;

  @override
  int get itemCount => mangas.length;

  @override
  Widget buildItem(BuildContext context, int index) {
    return tileBuilder(context, index, mangas[index]);
  }
}
