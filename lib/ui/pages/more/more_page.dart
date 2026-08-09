import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/service/log_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:manga_reader/ui/widgets/list_page.dart';

class MorePage extends ListPage {
  const MorePage({super.key});

  @override
  String get title => AppStrings.more;

  @override
  List<Widget> buildItems(BuildContext context) {
    return [
      section(
        AppStrings.manage,
        card([
          tile(
            icon: Icons.folder_open_rounded,
            title: AppStrings.pathManage,
            subtitle: AppStrings.pathManageSubtitle,
            color: Colors.blue,
            onTap: () => Get.toNamed(Routes.morePaths),
          ),
          tile(
            icon: Icons.folder_rounded,
            title: AppStrings.groupManage,
            subtitle: AppStrings.groupManageSubtitle,
            color: Colors.orange,
            onTap: () => Get.toNamed(Routes.moreGroupManage),
          ),
          tile(
            icon: Icons.cleaning_services_rounded,
            title: AppStrings.cacheManage,
            subtitle: AppStrings.cacheManageSubtitle,
            color: Colors.cyan,
            onTap: () => Get.toNamed(Routes.moreCache),
          ),
        ]),
      ),
      const SizedBox(height: 24),
      section(
        AppStrings.data,
        card([
          tile(
            icon: Icons.history_rounded,
            title: AppStrings.readingHistory,
            subtitle: AppStrings.readingHistorySubtitle,
            color: Colors.purple,
            onTap: () => Get.toNamed(Routes.moreHistory),
          ),
          tile(
            icon: Icons.bar_chart_rounded,
            title: AppStrings.readingStats,
            subtitle: AppStrings.readingStatsSubtitle,
            color: Colors.deepOrange,
            onTap: () => Get.toNamed(Routes.moreStats),
          ),
        ]),
      ),
      const SizedBox(height: 24),
      section(
        AppStrings.lan,
        card([
          tile(
            icon: Icons.wifi_rounded,
            title: AppStrings.lanService,
            subtitle: AppStrings.lanServiceSubtitle,
            color: Colors.green,
            onTap: () => Get.toNamed(Routes.lanServer),
          ),
        ]),
      ),
      const SizedBox(height: 24),
      section(
        AppStrings.settings,
        card([
          tile(
            icon: Icons.settings_rounded,
            title: AppStrings.settings,
            subtitle: AppStrings.appSettings,
            color: Colors.indigo,
            onTap: () => Get.toNamed(Routes.moreSettings),
          ),
        ]),
      ),
      const SizedBox(height: 24),
      section(
        AppStrings.about,
        card([
          tile(
            icon: Icons.info_outline_rounded,
            title: AppStrings.about,
            subtitle: 'v1.0.0',
            color: Colors.teal,
            trailing: const SizedBox.shrink(),
          ),
        ]),
      ),
      const SizedBox(height: 24),
      section(
        AppStrings.logs,
        card([
          tile(
            icon: Icons.share_rounded,
            title: AppStrings.exportLogs,
            subtitle: AppStrings.exportLogsSubtitle,
            color: Colors.brown,
            onTap: () async {
              final dirPath = logService.logDirectoryPath;
              if (dirPath == null) {
                Fluttertoast.showToast(msg: AppStrings.logDirUnavailable);
                return;
              }
              final dir = Directory(dirPath);
              if (!dir.existsSync()) {
                Fluttertoast.showToast(msg: AppStrings.noLogsToExport);
                return;
              }
              final files = dir
                  .listSync()
                  .whereType<File>()
                  .where((f) => f.path.endsWith('.log'))
                  .toList();
              if (files.isEmpty) {
                Fluttertoast.showToast(msg: AppStrings.noLogsToExport);
                return;
              }
              try {
                final xFiles = files.map((f) => XFile(f.path)).toList();
                await SharePlus.instance.share(ShareParams(files: xFiles));
              } catch (_) {
                Fluttertoast.showToast(msg: AppStrings.exportFailed);
              }
            },
          ),
        ]),
      ),
    ];
  }
}
