import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_author.dart';
import 'package:manga_reader/models/manga_filter.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/service/manga_filter_service.dart';
import 'package:manga_reader/ui/widgets/tag_chip.dart';

class FilterSheet extends StatefulWidget {
  final List<Manga> mangas;
  final String? groupName;
  final MangaFilter initial;
  final ValueChanged<MangaFilter> onApply;

  const FilterSheet({
    super.key,
    required this.mangas,
    required this.groupName,
    required this.initial,
    required this.onApply,
  });

  static Future<void> show({
    required List<Manga> mangas,
    required String? groupName,
    required MangaFilter initial,
    required ValueChanged<MangaFilter> onApply,
  }) {
    return showModalBottomSheet(
      context: Get.overlayContext!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: FilterSheet(
          mangas: mangas,
          groupName: groupName,
          initial: initial,
          onApply: onApply,
        ),
      ),
    );
  }

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late MangaFilter _filter;
  late final List<MangaAuthor> _authors;
  late final List<MangaTag> _tags;
  bool _showAllAuthors = false;
  final _authorQuery = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filter = widget.initial;
    final authors = <int, MangaAuthor>{};
    final tags = <int, MangaTag>{};
    for (final manga in widget.mangas) {
      if (widget.groupName != null && manga.groupName != widget.groupName) continue;
      final author = manga.metadata?.author;
      if (author != null) authors[author.id] = author;
      for (final tag in manga.metadata?.tags ?? const <MangaTag>[]) {
        tags[tag.id] = tag;
      }
    }
    _authors = authors.values.toList()..sort((a,b) => a.name.compareTo(b.name));
    _tags = tags.values.toList()..sort((a,b) => a.name.compareTo(b.name));
  }

  @override
  void dispose() {
    _authorQuery.dispose();
    super.dispose();
  }

  int get _matchCount => mangaFilterService
      .apply(
        mangas: widget.mangas,
        groupName: widget.groupName,
        filter: _filter,
      )
      .length;

  @override
  Widget build(BuildContext context) {
    final query = _authorQuery.text.trim().toLowerCase();
    final authors = _authors
        .where((a) => query.isEmpty || a.name.toLowerCase().contains(query))
        .toList();
    final shownAuthors = _showAllAuthors ? authors : authors.take(4).toList();

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const .vertical(top: .circular(16)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      AppStrings.filterWorks,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    onPressed: Get.back,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(AppStrings.authors, style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _authorQuery,
                decoration: const InputDecoration(
                  hintText: AppStrings.searchAuthors,
                  isDense: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _authorChip(AppStrings.allWorks, selected: _filter.authorId == null && !_filter.unidentifiedAuthor, onTap: () {
                    setState(() => _filter = _filter.copyWith(clearAuthor: true, unidentifiedAuthor: false));
                  }),
                  _authorChip(AppStrings.unidentifiedAuthor, selected: _filter.unidentifiedAuthor, onTap: () {
                    setState(() => _filter = _filter.copyWith(clearAuthor: true, unidentifiedAuthor: true));
                  }),
                  for (final author in shownAuthors)
                    _authorChip(author.name, selected: _filter.authorId == author.id, onTap: () {
                      setState(() => _filter = _filter.copyWith(authorId: author.id, unidentifiedAuthor: false));
                    }),
                  if (!_showAllAuthors && authors.length > 4)
                    _authorChip('${AppStrings.more} ›', selected: false, onTap: () {
                      setState(() => _showAllAuthors = true);
                    }),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(AppStrings.tags, style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  _authorChip(
                    AppStrings.tagMatchAny,
                    selected: _filter.tagMatchMode == TagMatchMode.any,
                    onTap: () => setState(
                      () => _filter = _filter.copyWith(tagMatchMode: TagMatchMode.any),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _authorChip(
                    AppStrings.tagMatchAll,
                    selected: _filter.tagMatchMode == TagMatchMode.all,
                    onTap: () => setState(
                      () => _filter = _filter.copyWith(tagMatchMode: TagMatchMode.all),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tag in _tags)
                    TagChip(
                      tag: tag,
                      selected: _filter.tagIds.contains(tag.id),
                      onTap: () {
                        final next = {..._filter.tagIds};
                        if (!next.add(tag.id)) next.remove(tag.id);
                        setState(() => _filter = _filter.copyWith(tagIds: next));
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  TextButton(
                    onPressed: () => setState(() => _filter = const MangaFilter()),
                    child: const Text(AppStrings.reset),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      widget.onApply(_filter);
                      Get.back();
                    },
                    child: Text(AppStrings.viewWorksCount(_matchCount)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _authorChip(String label, {required bool selected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? UiConfig.primaryColor : Colors.transparent,
          borderRadius: .circular(999),
          border: Border.all(
            color: selected ? UiConfig.primaryColor : Theme.of(context).dividerColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: selected ? Colors.white : null,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
