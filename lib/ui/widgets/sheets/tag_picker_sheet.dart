import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/ui/widgets/sheets/tag_edit_sheet.dart';

enum _TriState { none, partial, all }

class TagPickerSheet extends StatefulWidget {
  final List<String> mangaIds;

  const TagPickerSheet({super.key, required this.mangaIds});

  static Future<bool> show(List<String> mangaIds) async {
    final result = await showModalBottomSheet<bool>(
      context: Get.overlayContext!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: TagPickerSheet(mangaIds: mangaIds),
      ),
    );
    return result == true;
  }

  @override
  State<TagPickerSheet> createState() => _TagPickerSheetState();
}

class _TagPickerSheetState extends State<TagPickerSheet> {
  final _query = TextEditingController();
  List<MangaTag> _tags = [];
  final Map<int, _TriState> _initial = {};
  final Map<int, _TriState> _current = {};
  Map<int, int> _counts = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final tagsResult = await metadataRepo.allTags();
    if (tagsResult is! Ok<List<MangaTag>>) return;
    final tags = tagsResult.value;
    final countsResult = await metadataRepo.tagSelectionCounts(
      widget.mangaIds,
      tags.map((e) => e.id).toList(),
    );
    final counts = countsResult is Ok<Map<int, int>>
        ? countsResult.value
        : <int, int>{};
    final total = widget.mangaIds.length;
    setState(() {
      _tags = tags;
      _counts = counts;
      final ids = {for (final tag in tags) tag.id};
      _initial.removeWhere((id, _) => !ids.contains(id));
      _current.removeWhere((id, _) => !ids.contains(id));
      for (final tag in tags) {
        if (_initial.containsKey(tag.id)) continue;
        final count = counts[tag.id] ?? 0;
        final state = count == 0
            ? _TriState.none
            : count == total
            ? _TriState.all
            : _TriState.partial;
        _initial[tag.id] = state;
        _current[tag.id] = state;
      }
    });
  }

  void _cycle(int tagId) {
    final initial = _initial[tagId] ?? _TriState.none;
    final current = _current[tagId] ?? _TriState.none;
    setState(() {
      if (initial == _TriState.partial) {
        _current[tagId] = switch (current) {
          _TriState.partial => _TriState.all,
          _TriState.all => _TriState.none,
          _TriState.none => _TriState.partial,
        };
      } else if (current == _TriState.all) {
        _current[tagId] = _TriState.none;
      } else {
        _current[tagId] = _TriState.all;
      }
    });
  }

  Future<void> _createTag() async {
    final created = await TagEditSheet.show();
    if (created == null) return;
    await _load();
    setState(() {
      _initial.putIfAbsent(created.id, () => _TriState.none);
      _current[created.id] = _TriState.all;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final diff = <int, bool>{};
    for (final tag in _tags) {
      final before = _initial[tag.id] ?? _TriState.none;
      final after = _current[tag.id] ?? _TriState.none;
      if (before == after) continue;
      if (after == _TriState.all) diff[tag.id] = true;
      if (after == _TriState.none) diff[tag.id] = false;
    }
    final result = await metadataRepo.applyTagDiff(
      mangaIds: widget.mangaIds,
      addOrRemove: diff,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (result is Err) {
      Fluttertoast.showToast(msg: result.errMessage ?? AppStrings.saveChanges);
      return;
    }
    Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.text.trim().toLowerCase();
    final tags = _tags
        .where((t) => q.isEmpty || t.name.toLowerCase().contains(q))
        .toList();
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const .vertical(top: .circular(16)),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              AppStrings.selectedWorksCount(widget.mangaIds.length),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _query,
                  decoration: const InputDecoration(
                    hintText: AppStrings.searchOrCreateTag,
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              IconButton(
                onPressed: _createTag,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: tags.length,
              itemBuilder: (_, i) {
                final tag = tags[i];
                final state = _current[tag.id] ?? _TriState.none;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _cycle(tag.id),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Icon(switch (state) {
                            _TriState.all => Icons.check_box_rounded,
                            _TriState.partial =>
                              Icons.indeterminate_check_box_rounded,
                            _TriState.none =>
                              Icons.check_box_outline_blank_rounded,
                          }),
                          const SizedBox(width: 16),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Color(tag.color),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tag.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (state == _TriState.partial)
                            Text(
                              AppStrings.tagPartialCount(
                                _counts[tag.id] ?? 0,
                                widget.mangaIds.length,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Row(
            children: [
              TextButton(
                onPressed: Get.back,
                child: const Text(AppStrings.cancel),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text(AppStrings.saveChanges),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
