import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';
import 'package:manga_reader/ui/widgets/list_page.dart';

class EditPage extends ListPage {
  const EditPage({super.key});

  @override
  String get title => AppStrings.edit;

  @override
  bool get largeTitle => true;

  @override
  List<Widget> buildItems(BuildContext context) {
    return [
      section(AppStrings.mangaActions, card([
        tile(
          icon: AppIcons.merge, title: AppStrings.mergeMangas,
          subtitle: AppStrings.mergeMangasSubtitle,
          color: UiConfig.primaryColor,
          onTap: () => Get.toNamed(Routes.editMerge),
        ),
        tile(
          icon: AppIcons.archive, title: AppStrings.archiveMangas,
          subtitle: AppStrings.archiveMangasSubtitle,
          color: Colors.teal,
          onTap: () => Get.toNamed(Routes.editArchive),
        ),
      ])),
    ];
  }
}
