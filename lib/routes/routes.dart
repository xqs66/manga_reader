import 'package:get/get.dart';
import 'package:manga_reader/ui/pages/edit/archive_mangas/archive_mangas_page.dart';
import 'package:manga_reader/ui/pages/edit/merge_mangas/merge_mangas_page.dart';
import 'package:manga_reader/ui/pages/home/home_page.dart';
import 'package:manga_reader/ui/pages/lan/lan_discovery/lan_discovery_page.dart';
import 'package:manga_reader/ui/pages/lan/lan_server/lan_server_page.dart';
import 'package:manga_reader/ui/pages/lan/server_paths/server_paths_page.dart';
import 'package:manga_reader/ui/pages/more/cache/cache_manage_page.dart';
import 'package:manga_reader/ui/pages/more/history/reading_history_page.dart';
import 'package:manga_reader/ui/pages/more/manage/group_manage_page.dart';
import 'package:manga_reader/ui/pages/more/stats/reading_stats_page.dart';
import 'package:manga_reader/ui/pages/reader/reader_page.dart';
import 'package:manga_reader/ui/pages/mangas/mangas_page.dart';
import 'package:manga_reader/ui/pages/metadata/authors_page.dart';
import 'package:manga_reader/ui/pages/metadata/category_works_page.dart';
import 'package:manga_reader/ui/pages/metadata/tags_page.dart';
import 'package:manga_reader/ui/pages/more/manage/author_recognition_page.dart';
import 'package:manga_reader/ui/pages/more/manage/path_manage_page.dart';
import 'package:manga_reader/ui/pages/more/settings/read/read_settings_page.dart';
import 'package:manga_reader/ui/pages/more/settings/settings_page.dart';

class Routes {
  static const String root = '/';
  static const String reader = '/reader';
  static const String editMerge = '/edit/merge';
  static const String editArchive = '/edit/archive';
  static const String moreSettings = '/more/settings';
  static const String morePaths = '/more/paths';
  static const String moreReadSetting = '/more/readSetting';
  static const String moreGroupManage = '/more/groupManage';
  static const String moreHistory = '/more/history';
  static const String moreStats = '/more/stats';
  static const String moreCache = '/more/cache';
  static const String lanServer = '/lan/server';
  static const String lanDiscovery = '/lan/discovery';
  static const String lanBookshelf = '/lan/bookshelf';
  static const String lanServerPaths = '/lan/serverPaths';
  static const String authors = '/metadata/authors';
  static const String tags = '/metadata/tags';
  static const String categoryWorks = '/metadata/categoryWorks';
  static const String authorRecognition = '/more/authorRecognition';

  static final pages = [
    GetPage(name: root, page: () => HomePage()),
    GetPage(name: reader, page: () => ReaderPage()),
    GetPage(name: moreSettings, page: () => const SettingsPage()),
    GetPage(name: morePaths, page: () => const PathManagePage()),
    GetPage(name: moreReadSetting, page: () => const ReadSettingsPage()),
    GetPage(name: moreGroupManage, page: () => const GroupManagePage()),
    GetPage(name: moreHistory, page: () => const ReadingHistoryPage()),
    GetPage(name: moreStats, page: () => const ReadingStatsPage()),
    GetPage(name: moreCache, page: () => const CacheManagePage()),
    GetPage(name: editMerge, page: () => MergeMangasPage()),
    GetPage(name: editArchive, page: () => const ArchiveMangasPage()),
    GetPage(name: lanServer, page: () => const LanServerPage()),
    GetPage(name: lanDiscovery, page: () => const LanDiscoveryPage()),
    GetPage(name: lanBookshelf, page: () => MangasPage.remote(Get.arguments)),
    GetPage(name: lanServerPaths, page: () => const ServerPathsPage()),
    GetPage(name: authors, page: () => const AuthorsPage()),
    GetPage(name: tags, page: () => const TagsPage()),
    GetPage(name: categoryWorks, page: () => CategoryWorksPage()),
    GetPage(name: authorRecognition, page: () => const AuthorRecognitionPage()),
  ];
}
