import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/ui/widgets/sheets/tag_edit_sheet.dart';

enum TagPickState { none, partial, all }

class TagPickerSheetController extends GetxController {
  TagPickerSheetController(this.mangaIds);

  static const bodyId = 'tagPickerBody';

  final List<String> mangaIds;
  final query = TextEditingController();
  List<MangaTag> tags = [];
  final Map<int, TagPickState> initial = {};
  final Map<int, TagPickState> current = {};
  Map<int, int> counts = {};
  bool saving = false;

  MetadataRepository get _repo => Get.isRegistered<MetadataRepository>()
      ? Get.find<MetadataRepository>()
      : metadataRepo;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    query.dispose();
    super.onClose();
  }

  List<MangaTag> get visibleTags {
    final q = query.text.trim().toLowerCase();
    return tags
        .where((t) => q.isEmpty || t.name.toLowerCase().contains(q))
        .toList();
  }

  Future<void> load() async {
    final tagsResult = await _repo.allTags();
    if (tagsResult is! Ok<List<MangaTag>>) return;
    final loaded = tagsResult.value;
    final countsResult = await _repo.tagSelectionCounts(
      mangaIds,
      loaded.map((e) => e.id).toList(),
    );
    final nextCounts = countsResult is Ok<Map<int, int>>
        ? countsResult.value
        : <int, int>{};
    final total = mangaIds.length;
    tags = loaded;
    counts = nextCounts;
    final ids = {for (final tag in loaded) tag.id};
    initial.removeWhere((id, _) => !ids.contains(id));
    current.removeWhere((id, _) => !ids.contains(id));
    for (final tag in loaded) {
      if (initial.containsKey(tag.id)) continue;
      final count = nextCounts[tag.id] ?? 0;
      final state = count == 0
          ? TagPickState.none
          : count == total
          ? TagPickState.all
          : TagPickState.partial;
      initial[tag.id] = state;
      current[tag.id] = state;
    }
    if (!isClosed) update([bodyId]);
  }

  void onQueryChanged() => update([bodyId]);

  void cycle(int tagId) {
    final before = initial[tagId] ?? TagPickState.none;
    final now = current[tagId] ?? TagPickState.none;
    if (before == TagPickState.partial) {
      current[tagId] = switch (now) {
        TagPickState.partial => TagPickState.all,
        TagPickState.all => TagPickState.none,
        TagPickState.none => TagPickState.partial,
      };
    } else if (now == TagPickState.all) {
      current[tagId] = TagPickState.none;
    } else {
      current[tagId] = TagPickState.all;
    }
    update([bodyId]);
  }

  Future<void> createTag() async {
    final created = await TagEditSheet.show();
    if (created == null) return;
    await load();
    initial.putIfAbsent(created.id, () => TagPickState.none);
    current[created.id] = TagPickState.all;
    update([bodyId]);
  }

  Future<void> save() async {
    saving = true;
    update([bodyId]);
    final diff = <int, bool>{};
    for (final tag in tags) {
      final before = initial[tag.id] ?? TagPickState.none;
      final after = current[tag.id] ?? TagPickState.none;
      if (before == after) continue;
      if (after == TagPickState.all) diff[tag.id] = true;
      if (after == TagPickState.none) diff[tag.id] = false;
    }
    final result = await _repo.applyTagDiff(
      mangaIds: mangaIds,
      addOrRemove: diff,
    );
    if (isClosed) return;
    saving = false;
    update([bodyId]);
    if (result is Err) {
      Fluttertoast.showToast(msg: result.errMessage ?? AppStrings.saveChanges);
      return;
    }
    Get.back(result: true);
  }
}
