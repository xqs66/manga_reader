import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/ui/widgets/sheets/tag_picker_sheet_controller.dart';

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
  late final String _tag;
  late final TagPickerSheetController controller;

  @override
  void initState() {
    super.initState();
    _tag = UniqueKey().toString();
    controller = Get.put(
      TagPickerSheetController(widget.mangaIds),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<TagPickerSheetController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TagPickerSheetController>(
      tag: _tag,
      id: TagPickerSheetController.bodyId,
      builder: (controller) {
        final tags = controller.visibleTags;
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
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.query,
                      decoration: const InputDecoration(
                        hintText: AppStrings.searchOrCreateTag,
                        isDense: true,
                      ),
                      onChanged: (_) => controller.onQueryChanged(),
                    ),
                  ),
                  IconButton(
                    onPressed: controller.createTag,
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
                    final state =
                        controller.current[tag.id] ?? TagPickState.none;
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => controller.cycle(tag.id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              Icon(switch (state) {
                                TagPickState.all => Icons.check_box_rounded,
                                TagPickState.partial =>
                                  Icons.indeterminate_check_box_rounded,
                                TagPickState.none =>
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
                              if (state == TagPickState.partial)
                                Text(
                                  AppStrings.tagPartialCount(
                                    controller.counts[tag.id] ?? 0,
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
                    onPressed: controller.saving ? null : controller.save,
                    child: const Text(AppStrings.saveChanges),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
