import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/discovered_server.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/ui/pages/mangas/mangas_page_controller.dart';
import 'package:manga_reader/ui/widgets/dialogs/common_dialog.dart';

Future<void> showDirectorySheet(
  BuildContext context,
  MangasPageController controller,
) async {
  final path = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => _ShelfSheet(
      title: AppStrings.switchDirectory,
      children: [
        for (final path in controller.localPaths)
          ListTile(
            selected: path == controller.state.currentPath,
            selectedColor: UiConfig.primaryColor,
            leading: const Icon(Icons.folder_outlined),
            title: Text(
              controller.directoryName(path),
              maxLines: 1,
              overflow: .ellipsis,
            ),
            subtitle: Text(path, maxLines: 2, overflow: .ellipsis),
            trailing: Row(
              mainAxisSize: .min,
              children: [
                Text(AppStrings.countMangaUnit(controller.mangaCount(path))),
                const SizedBox(width: 8),
                SizedBox(
                  width: 20,
                  child: path == controller.state.currentPath
                      ? const Icon(Icons.check_rounded, size: 20)
                      : null,
                ),
              ],
            ),
            onTap: () => Navigator.pop(sheetContext, path),
          ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.computer_rounded),
          title: const Text(AppStrings.lanBookshelf),
          onTap: () {
            Navigator.pop(sheetContext);
            showLanSheet(context, controller);
          },
        ),
        ListTile(
          leading: const Icon(Icons.folder_copy_outlined),
          title: const Text(AppStrings.pathManageSubtitle),
          onTap: () {
            Navigator.pop(sheetContext);
            Get.toNamed(Routes.morePaths);
          },
        ),
      ],
    ),
  );
  if (path != null && controller.localPaths.contains(path)) {
    await controller.enterMangaDir(path);
  }
}

Future<void> showLanSheet(
  BuildContext context,
  MangasPageController controller,
) async {
  if (controller.state.savedServers.isEmpty) {
    return controller.openAddServer();
  }
  final server = await showModalBottomSheet<DiscoveredServer>(
    context: context,
    showDragHandle: true,
    builder: (context) => GetBuilder<MangasPageController>(
      id: MangasPageController.serversId,
      builder: (controller) => _ShelfSheet(
        title: AppStrings.lanBookshelf,
        children: [
          for (final server in controller.state.savedServers)
            ListTile(
              leading: const Icon(Icons.computer_rounded),
              title: Text(server.displayName),
              subtitle: Text('${server.host}:${server.port}'),
              onTap: () => Navigator.pop(context, server),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: AppStrings.deleteServer,
                onPressed: () => Get.dialog(
                  CommonDialog(
                    title: AppStrings.deleteServer,
                    content: Text(
                      AppStrings.confirmDeleteServer(server.displayName),
                    ),
                    onConfirm: () {
                      controller.removeConnectedServer(server);
                      Get.back();
                    },
                  ),
                ),
              ),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.add_rounded),
            title: const Text(AppStrings.addServer),
            onTap: () {
              Navigator.pop(context);
              controller.openAddServer();
            },
          ),
        ],
      ),
    ),
  );
  if (server != null) await controller.onServerTap(server);
}

class _ShelfSheet extends StatelessWidget {
  const _ShelfSheet({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 12),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          ...children,
        ],
      ),
    );
  }
}
