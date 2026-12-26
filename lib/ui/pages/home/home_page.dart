import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/ui/pages/edit/edit_page.dart';
import 'package:manga_reader/ui/pages/more/more_page.dart';
import 'package:manga_reader/ui/pages/mangas/mangas_page.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';

import 'home_page_controller.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _controller = Get.put(HomePageController(), permanent: true);
  final _state = Get.find<HomePageController>().state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBody() {
    return GetBuilder<HomePageController>(
      id: _controller.homePageId,
      builder: (_) {
        // IndexedStack keeps every tab's State alive, so switching away and
        // back preserves scroll position and selection instead of rebuilding.
        return IndexedStack(
          index: _state.pageIndex,
          children: [
            const EditPage(key: ValueKey('edit')),
            MangasPage(key: ValueKey('mangas')),
            const MorePage(key: ValueKey('more')),
          ],
        );
      },
    );
  }

  Widget _buildBottomNavigationBar() {
    return GetBuilder<HomePageController>(
      id: _controller.bottomBarId,
      builder: (_) {
        if (!_state.showBottomBar) return const SizedBox.shrink();
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final line = isDark ? UiConfig.lineDark : UiConfig.line;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: isDark ? UiConfig.bgDark : UiConfig.bg,
            border: Border(top: BorderSide(color: line)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 62,
              child: Row(
                children: [
                  _tab(0, AppIcons.pencil, AppStrings.edit, isDark),
                  _tab(1, AppIcons.books, AppStrings.bookshelf, isDark),
                  _tab(2, AppIcons.moreHoriz, AppStrings.more, isDark),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _tab(int index, AppIcons icon, String label, bool isDark) {
    final selected = _state.pageIndex == index;
    final mute = isDark ? UiConfig.muteDark : UiConfig.mute;
    final color = selected ? UiConfig.primaryColor : mute;
    return Expanded(
      child: InkWell(
        onTap: () => _controller.handleBottomBarTabIndexChanged(index),
        child: Column(
          mainAxisAlignment: .center,
          children: [
            AppIcon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: 16,
              height: 3,
              decoration: BoxDecoration(
                color: selected ? UiConfig.primaryColor : Colors.transparent,
                borderRadius: .circular(999),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
