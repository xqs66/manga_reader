import 'dart:io';

import 'package:get/get.dart';
import 'package:manga_reader/service/base/config_bean.dart';
import 'package:manga_reader/service/base/service_lifecircle_bean.dart';
import 'package:manga_reader/service/local_manga_service.dart';
import 'package:manga_reader/service/storage_service.dart';
import 'package:manga_reader/core/utils/permission_util.dart';
import 'package:manga_reader/models/discovered_server.dart';

PathSetting pathSetting = PathSetting();

class PathSetting extends ConfigBean with ServiceBeanMixin{
  late final RxList<String> paths;

  @override
  List<ServiceLifeCircleBean> get initDependencies => [storageService];

  @override
  Future<void> doAfterReady() async {}

  @override
  Future<void> doInit() async {
    final List<String> savedPaths = (storageService.read('manga_paths') ?? [])
        .cast<String>();
    savedPaths.removeWhere((path) => !Directory(path).existsSync());
    paths = savedPaths.obs;
  }

  Future<void> addPath(String path) async {
    final isPermissionGranted = await PermissionUtil.checkAndRequestStoragePermission();
    if (!isPermissionGranted) return;

    if (paths.contains(path) || path.isEmpty) return;
    // The bookshelf observes paths synchronously and reads the cache immediately.
    final mangas = await localMangaService.loadMangasInDir(Directory(path), concurrency: 3);
    if (paths.contains(path)) return;
    localMangaService.settingPath2Mangas[path] = mangas;
    paths.add(path);
    await saveConfig('manga_paths', paths);
  }

  void removePath(String path) {
    if (!paths.contains(path)) return;
    paths.remove(path);
    localMangaService.settingPath2Mangas.remove(path);
    saveConfig('manga_paths', paths);
  }

  void loadPathConfig() {
    final List<String> savedPaths = storageService.read<List<String>>('manga_paths') ?? [];
    paths.assignAll(savedPaths);
  }

  List<DiscoveredServer> readSavedServers() {
    final raw = storageService.read<List<dynamic>>(_savedServersKey);
    if (raw == null) return [];
    return raw
        .cast<Map<String, dynamic>>()
        .map(DiscoveredServer.fromJson)
        .toList();
  }

  Future<void> saveSavedServers(List<DiscoveredServer> servers) =>
      saveConfig(_savedServersKey, servers.map((s) => s.toJson()).toList());

  static const _savedServersKey = 'lan_saved_servers';
}
