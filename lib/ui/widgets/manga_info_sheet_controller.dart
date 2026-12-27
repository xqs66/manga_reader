import 'package:get/get.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/core/utils/manga_format.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/result.dart';
import 'package:path/path.dart' as p;

class MangaInfoSheetController extends GetxController {
  MangaInfoSheetController({
    required this.manga,
    required this.readOnly,
  });

  static const bodyId = 'mangaInfoBody';

  final bool readOnly;
  Manga manga;

  MetadataRepository get _repo => Get.isRegistered<MetadataRepository>()
      ? Get.find<MetadataRepository>()
      : metadataRepo;

  String get archiveSuffix =>
      isMangaArchive(manga.path) ? p.extension(manga.path) : '';

  bool get isEpub => manga.path.endsWith('.epub');

  bool get isArchive => isMangaArchive(manga.path);

  @override
  void onInit() {
    super.onInit();
    if (!readOnly) reload();
  }

  Future<void> reload() async {
    final id = manga.id;
    final attached = await _repo.attachMetadata([manga]);
    if (isClosed || manga.id != id) return;
    final value = attached.okValue;
    if (value == null || value.isEmpty) return;
    manga = value.first;
    update([bodyId]);
  }

  void applyRename(Manga renamed) {
    manga = renamed;
    update([bodyId]);
  }

  Future<void> afterEdit() async {
    final refreshed = await _repo.refreshLocalCaches();
    if (refreshed is Err<void>) return;
    await reload();
  }
}
