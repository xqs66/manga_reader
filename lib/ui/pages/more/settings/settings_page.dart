import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:manga_reader/settings/theme_setting.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';
import 'package:manga_reader/ui/widgets/list_page.dart';
import 'package:manga_reader/ui/widgets/styled_menu.dart';

class SettingsPage extends ListPage {
  const SettingsPage({super.key});

  @override
  String get title => AppStrings.settings;

  static const _themeLabels = {
    ThemeMode.system: AppStrings.followSystem, ThemeMode.light: AppStrings.lightMode, ThemeMode.dark: AppStrings.darkMode,
  };
  @override
  List<Widget> buildItems(BuildContext context) {
    return [
      section(AppStrings.display, card([
        Obx(() => _themeTile()),
        Obx(() => _layoutTile()),
      ])),
      const SizedBox(height: 24),
      section(AppStrings.mangaInfoDisplay, card([
        Obx(() => _titleModeTile()),
        Obx(() => SwitchListTile(
              title: const Text(AppStrings.showAuthor),
              value: metadataSetting.showAuthor.value,
              onChanged: metadataSetting.saveShowAuthor,
            )),
        Obx(() => SwitchListTile(
              title: const Text(AppStrings.showListTags),
              value: metadataSetting.showListTags.value,
              onChanged: metadataSetting.saveShowListTags,
            )),
      ])),
      const SizedBox(height: 24),
      section(AppStrings.read, card([
        tile(
          icon: AppIcons.book, title: AppStrings.readingSettings,
          subtitle: AppStrings.readingSettingsSubtitle,
          color: UiConfig.primaryColor,
          onTap: () => Get.toNamed(Routes.moreReadSetting),
        ),
      ])),
    ];
  }

  Widget _themeTile() {
    final currentMode = themeSetting.currentMode.value;
    return tile(
      icon: AppIcons.sun, title: AppStrings.theme,
      subtitle: AppStrings.switchTheme, color: Colors.orange,
      trailing: StyledPopupMenu<ThemeMode>(
        items: ThemeMode.values.map((mode) {
          final isCurrent = currentMode == mode;
          return StyledPopupItem<ThemeMode>(
            value: mode, label: _themeLabels[mode]!,
            isSelected: isCurrent,
            onSelected: (m) => themeSetting.setMode(m),
          );
        }).toList(),
        child: Row(
          mainAxisSize: .min,
          children: [
            Text(_themeLabels[currentMode]!, style: const TextStyle(fontSize: 14, color: UiConfig.mute)),
            const SizedBox(width: 4),
            const Text('›', style: TextStyle(fontSize: 18, color: UiConfig.mute)),
          ],
        ),
      ),
    );
  }

  Widget _titleModeTile() {
    final current = metadataSetting.titleMode.value;
    return ListTile(
      title: const Text(AppStrings.mangaTitleDisplay),
      trailing: StyledPopupMenu<MangaTitleMode>(
        items: [
          StyledPopupItem(
            value: MangaTitleMode.parsed,
            label: AppStrings.showParsedTitle,
            isSelected: current == MangaTitleMode.parsed,
            onSelected: metadataSetting.saveTitleMode,
          ),
          StyledPopupItem(
            value: MangaTitleMode.original,
            label: AppStrings.showOriginalName,
            isSelected: current == MangaTitleMode.original,
            onSelected: metadataSetting.saveTitleMode,
          ),
        ],
        child: Text(
          current == MangaTitleMode.original
              ? AppStrings.showOriginalName
              : AppStrings.showParsedTitle,
        ),
      ),
    );
  }

  Widget _layoutTile() {
    return tile(
      icon: AppIcons.grid, title: AppStrings.bookshelfLayout,
      subtitle: AppStrings.switchLayout, color: Colors.indigo,
      trailing: StyledPopupMenu<BookshelfLayout>(
        items: BookshelfLayout.values.map((layout) {
          final isCurrent = readSetting.bookshelfLayout.value == layout;
          return StyledPopupItem<BookshelfLayout>(
            value: layout,
            label: layout == BookshelfLayout.list ? AppStrings.list : AppStrings.grid,
            isSelected: isCurrent,
            onSelected: (l) => readSetting.saveBookshelfLayout(l),
          );
        }).toList(),
        child: Row(
          mainAxisSize: .min,
          children: [
            Text(
              readSetting.bookshelfLayout.value == BookshelfLayout.list ? AppStrings.list : AppStrings.grid,
              style: const TextStyle(fontSize: 14, color: UiConfig.mute),
            ),
            const SizedBox(width: 4),
            const Text('›', style: TextStyle(fontSize: 18, color: UiConfig.mute)),
          ],
        ),
      ),
    );
  }
}
