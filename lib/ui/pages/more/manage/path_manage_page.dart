import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/extensions/string_ext.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:manga_reader/core/utils/file_util.dart';

import 'package:manga_reader/settings/path_setting.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';

class PathManagePage extends StatefulWidget {
  const PathManagePage({super.key});

  @override
  State<PathManagePage> createState() => _PathManagePageState();
}

class _PathManagePageState extends State<PathManagePage> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.mangaSourcePath), centerTitle: false),
      floatingActionButton: FloatingActionButton(
        onPressed: _handleAddPath,
        child: const Icon(Icons.add_rounded),
      ),
      body: Obx(
        () => pathSetting.paths.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    const Icon(
                      Icons.folder_off_rounded,
                      size: 64,
                      color: UiConfig.muteDark,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      AppStrings.noSourcePath,
                      style: TextStyle(
                        fontSize: 16,
                        color: UiConfig.mute,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _handleAddPath,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text(AppStrings.addPath),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 88),
                itemCount: pathSetting.paths.length,
                itemBuilder: (context, index) {
                  final path = pathSetting.paths[index];
                  final mangas =
                      localMangaService.settingPath2Mangas[path] ?? [];
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Theme.of(context).dividerColor),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 6),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: isDark ? UiConfig.primarySoftDark : UiConfig.primarySoft,
                          borderRadius: .circular(12),
                        ),
                        child: const Center(
                          child: AppIcon(
                            AppIcons.folder,
                            color: UiConfig.primaryColor,
                            size: 18,
                          ),
                        ),
                      ),
                      title: Text(
                        path.displayPath(),
                        maxLines: 1,
                        overflow: .ellipsis,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        AppStrings.countMangaUnit(mangas.length),
                        style: const TextStyle(
                          fontSize: 12,
                          color: UiConfig.mute,
                        ),
                      ),
                      trailing: IconButton(
                        onPressed: () => pathSetting.removePath(path),
                        icon: const AppIcon(AppIcons.close, size: 18),
                        color: UiConfig.danger,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _handleAddPath() async {
    final dir = await FileUtil.selectDir();
    if (dir != null) {
      pathSetting.addPath(dir.path);
    }
  }
}
