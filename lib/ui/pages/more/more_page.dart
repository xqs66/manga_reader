import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/service/log_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';
import 'package:manga_reader/ui/widgets/list_page.dart';

class MorePage extends ListPage {
  const MorePage({super.key});

  @override
  String get title => AppStrings.more;

  @override
  bool get largeTitle => true;

  @override
  List<Widget> buildItems(BuildContext context) {
    return [
      section(
        AppStrings.manage,
        card([
          tile(
            icon: AppIcons.folder,
            title: AppStrings.pathManage,
            subtitle: AppStrings.pathManageSubtitle,
            color: Colors.blue,
            onTap: () => Get.toNamed(Routes.morePaths),
          ),
          tile(
            icon: AppIcons.pencil,
            title: AppStrings.authorRecognition,
            subtitle: AppStrings.recognitionRulesHint,
            color: Colors.teal,
            onTap: () => Get.toNamed(Routes.authorRecognition),
          ),
          tile(
            icon: AppIcons.grid,
            title: AppStrings.groupManage,
            subtitle: AppStrings.groupManageSubtitle,
            color: Colors.orange,
            onTap: () => Get.toNamed(Routes.moreGroupManage),
          ),
          tile(
            icon: AppIcons.trash,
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
            icon: AppIcons.history,
            title: AppStrings.readingHistory,
            subtitle: AppStrings.readingHistorySubtitle,
            color: Colors.purple,
            onTap: () => Get.toNamed(Routes.moreHistory),
          ),
          tile(
            icon: AppIcons.chart,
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
            icon: AppIcons.wifi,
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
            icon: AppIcons.settings,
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
            icon: AppIcons.info,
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
            icon: AppIcons.share,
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
