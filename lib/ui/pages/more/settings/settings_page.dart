import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:manga_reader/settings/theme_setting.dart';
import 'package:manga_reader/ui/widgets/list_page.dart';
import 'package:manga_reader/ui/widgets/styled_menu.dart';

class SettingsPage extends ListPage {
  const SettingsPage({super.key});

  @override
  String get title => AppStrings.settings;

  static const _themeLabels = {
    ThemeMode.system: AppStrings.followSystem, ThemeMode.light: AppStrings.lightMode, ThemeMode.dark: AppStrings.darkMode,
  };
  static const _themeIcons = {
    ThemeMode.system: Icons.settings_brightness_rounded,
    ThemeMode.light: Icons.light_mode_rounded,
    ThemeMode.dark: Icons.dark_mode_rounded,
  };

  @override
  List<Widget> buildItems(BuildContext context) {
    return [
      section(AppStrings.display, card([
        Obx(() => _themeTile()),
        Obx(() => _layoutTile()),
      ])),
      const SizedBox(height: 24),
      section(AppStrings.read, card([
        tile(
          icon: Icons.book_rounded, title: AppStrings.readingSettings,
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
      icon: _themeIcons[currentMode]!, title: AppStrings.theme,
      subtitle: AppStrings.switchTheme, color: Colors.orange,
      trailing: StyledPopupMenu<ThemeMode>(
        items: ThemeMode.values.map((mode) {
          final isCurrent = currentMode == mode;
          return StyledPopupItem<ThemeMode>(
            value: mode, label: _themeLabels[mode]!,
            icon: _themeIcons[mode], isSelected: isCurrent,
            onSelected: (m) => themeSetting.setMode(m),
          );
        }).toList(),
        child: Row(
          mainAxisSize: .min,
          children: [
            Text(_themeLabels[currentMode]!, style: const TextStyle(fontSize: 14, color: Color(0xFF616161))),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFF616161)),
          ],
        ),
      ),
    );
  }

  Widget _layoutTile() {
    return tile(
      icon: Icons.grid_view_rounded, title: AppStrings.bookshelfLayout,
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
              style: const TextStyle(fontSize: 14, color: Color(0xFF616161)),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFF616161)),
          ],
        ),
      ),
    );
  }
}
