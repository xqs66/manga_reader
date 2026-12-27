import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/ui/widgets/sheets/tag_edit_sheet_controller.dart';

export 'package:manga_reader/ui/widgets/sheets/tag_edit_sheet_controller.dart'
    show tagPresetColors;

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
  late final String _tag;
  late final TagEditSheetController controller;

  @override
  void initState() {
    super.initState();
    _tag = UniqueKey().toString();
    controller = Get.put(TagEditSheetController(widget.tag), tag: _tag);
  }

  @override
  void dispose() {
    Get.delete<TagEditSheetController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TagEditSheetController>(
      tag: _tag,
      id: TagEditSheetController.bodyId,
      builder: (controller) {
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
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller.name,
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
                      onTap: () => controller.selectColor(color),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Color(color),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: controller.color == color
                                ? Colors.black
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: const InputDecoration(
                  hintText: AppStrings.customColor,
                ),
                onSubmitted: controller.applyCustomColor,
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: controller.save,
                  child: const Text(AppStrings.saveChanges),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
