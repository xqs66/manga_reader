import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';
import 'package:manga_reader/ui/pages/metadata/tags_page_controller.dart';
import 'package:manga_reader/ui/widgets/dialogs/common_dialog.dart';
import 'package:manga_reader/ui/widgets/styled_menu.dart';

class TagsPage extends StatelessWidget {
  const TagsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TagsPageController());
    final state = controller.state;

    return GetBuilder<TagsPageController>(
      id: TagsPageController.appBarId,
      builder: (_) {
        return Scaffold(
          appBar: AppBar(
            title: state.searching
                ? TextField(
                    controller: state.query,
                    autofocus: true,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: AppStrings.tags,
                    ),
                    onChanged: (_) => controller.onQueryChanged(),
                  )
                : Text(
                    state.managing ? AppStrings.manageAllTags : AppStrings.tags,
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
            actions: [
              IconButton(
                onPressed: controller.toggleSearch,
                icon: const Icon(Icons.search_rounded),
              ),
              IconButton(
                onPressed: controller.toggleSort,
                icon: const Icon(Icons.sort_rounded),
              ),
              IconButton(
                tooltip: state.managing
                    ? AppStrings.finish
                    : AppStrings.manageAllTags,
                onPressed: controller.toggleManagement,
                icon: Icon(
                  state.managing ? Icons.check_rounded : Icons.edit_outlined,
                ),
              ),
              if (state.managing)
                IconButton(
                  onPressed: controller.createTag,
                  icon: const Icon(Icons.add_rounded),
                ),
            ],
          ),
          body: GetBuilder<TagsPageController>(
            id: TagsPageController.bodyId,
            builder: (_) {
              final tags = controller.visibleTags;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tags.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 2.0,
                        ),
                    itemBuilder: (_, i) => _card(context, controller, tags[i]),
                  ),
                  const SizedBox(height: 12),
                  if (!state.managing)
                    ListTile(
                      title: const Text(AppStrings.untagged),
                      trailing: Text(
                        '${AppStrings.countUnitN(state.untagged)} ›',
                      ),
                      onTap: controller.openUntagged,
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  void _menu(
    BuildContext context,
    TagsPageController controller,
    TagCount item,
  ) {
    StyledActionSheet.show(
      context: context,
      title: item.tag.name,
      actions: [
        StyledAction(
          label: AppStrings.rename,
          onPressed: () => controller.renameTag(item),
        ),
        StyledAction(
          label: AppStrings.deleteTag,
          isDestructive: true,
          onPressed: () {
            Get.dialog(
              CommonDialog(
                title: AppStrings.deleteTag,
                content: Text(AppStrings.deleteTagConfirm(item.count)),
                onConfirm: () => controller.deleteTag(item),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _card(
    BuildContext context,
    TagsPageController controller,
    TagCount item,
  ) {
    return InkWell(
      onTap: controller.state.managing
          ? () => _menu(context, controller, item)
          : () => controller.openTag(item),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          borderRadius: .circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Color(item.tag.color),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.tag.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(AppStrings.countUnitN(item.count)),
          ],
        ),
      ),
    );
  }
}
