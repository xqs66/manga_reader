import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/models/result.dart';

const tagPresetColors = <int>[
  0xFF1D9BF0,
  0xFFE85D75,
  0xFFF0A31D,
  0xFF3CB371,
  0xFF7B68EE,
  0xFF20B2AA,
  0xFFCD853F,
  0xFF708090,
];

class TagEditSheet extends StatefulWidget {
  final MangaTag? tag;

  const TagEditSheet({super.key, this.tag});

  static Future<MangaTag?> show({MangaTag? tag}) {
    return showModalBottomSheet<MangaTag>(
      context: Get.overlayContext!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: TagEditSheet(tag: tag),
      ),
    );
  }

  @override
  State<TagEditSheet> createState() => _TagEditSheetState();
}

class _TagEditSheetState extends State<TagEditSheet> {
  late final TextEditingController _name;
  late int _color;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.tag?.name ?? '');
    _color = widget.tag?.color ?? tagPresetColors.first;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    if (widget.tag == null) {
      final result = await metadataRepo.createTag(name, _color);
      if (result is Ok<MangaTag>) Get.back(result: result.value);
      return;
    }
    final result = await metadataRepo.updateTag(widget.tag!.id, name: name, color: _color);
    if (result is Ok) {
      Get.back(result: widget.tag!.copyWith(name: name, color: _color));
    }
  }

  @override
  Widget build(BuildContext context) {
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.tag == null ? AppStrings.createTag : AppStrings.editTag,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            autofocus: true,
            decoration: const InputDecoration(hintText: AppStrings.tags),
          ),
          const SizedBox(height: 12),
          const Text(AppStrings.tagColor),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: [
              for (final color in tagPresetColors)
                GestureDetector(
                  onTap: () => setState(() => _color = color),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Color(color),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _color == color ? Colors.black : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(hintText: AppStrings.customColor),
            onSubmitted: (value) {
              final hex = value.replaceAll('#', '');
              final parsed = int.tryParse(hex, radix: 16);
              if (parsed == null) return;
              setState(() => _color = hex.length <= 6 ? (0xFF000000 | parsed) : parsed);
            },
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(onPressed: _save, child: const Text(AppStrings.saveChanges)),
          ),
        ],
      ),
    );
  }
}
