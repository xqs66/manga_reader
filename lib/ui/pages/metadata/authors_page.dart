import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';
import 'package:manga_reader/core/utils/author_index.dart';
import 'package:manga_reader/ui/pages/metadata/authors_page_controller.dart';

class AuthorsPage extends StatelessWidget {
  const AuthorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AuthorsPageController());
    final state = controller.state;

    return GetBuilder<AuthorsPageController>(
      id: AuthorsPageController.appBarId,
      builder: (_) {
        return Scaffold(
          appBar: AppBar(
            title: state.searching
                ? TextField(
                    controller: state.query,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: AppStrings.authors,
                      border: InputBorder.none,
                    ),
                    onChanged: (_) => controller.onQueryChanged(),
                  )
                : const Text(AppStrings.authors),
            actions: [
              IconButton(
                onPressed: controller.toggleSearch,
                icon: const Icon(Icons.search_rounded),
              ),
              IconButton(
                onPressed: controller.toggleSort,
                icon: const Icon(Icons.sort_rounded),
              ),
            ],
          ),
          body: GetBuilder<AuthorsPageController>(
            id: AuthorsPageController.bodyId,
            builder: (_) {
              final authors = controller.visibleAuthors;
              return ListView(
                children: [
                  ListTile(
                    title: const Text(AppStrings.allAuthors),
                    trailing: Text('${state.authors.length}'),
                  ),
                  if (state.sortByCount)
                    ...authors.map((item) => _tile(controller, item))
                  else
                    ..._grouped(controller, authors),
                  ListTile(
                    title: const Text(AppStrings.unidentifiedAuthor),
                    trailing: Text(
                      '${AppStrings.countUnitN(state.unidentified)} ›',
                    ),
                    onTap: controller.openUnidentified,
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  List<Widget> _grouped(
    AuthorsPageController controller,
    List<AuthorCount> authors,
  ) {
    final groups = <String, List<AuthorCount>>{};
    for (final author in authors) {
      (groups[authorIndexLetter(author.author.name)] ??= []).add(author);
    }
    final keys = groups.keys.toList()..sort();
    if (keys.remove('#')) keys.add('#');
    return [
      for (final key in keys) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            key,
            style: const TextStyle(
              color: UiConfig.mute,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ...groups[key]!.map((item) => _tile(controller, item)),
      ],
    ];
  }

  Widget _tile(AuthorsPageController controller, AuthorCount item) {
    return ListTile(
      title: Text(item.author.name),
      trailing: Text('${AppStrings.countUnitN(item.count)} ›'),
      onTap: () => controller.openAuthor(item),
    );
  }
}
