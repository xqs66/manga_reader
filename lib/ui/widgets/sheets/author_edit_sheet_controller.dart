import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/models/manga_author.dart';
import 'package:manga_reader/models/result.dart';

class AuthorEditSheetController extends GetxController {
  AuthorEditSheetController({required this.mangaId, String? currentName})
    : name = TextEditingController(text: currentName ?? '');

  static const bodyId = 'authorEditBody';

  final String mangaId;
  final TextEditingController name;
  List<MangaAuthor> authors = [];

  MetadataRepository get _repo => Get.isRegistered<MetadataRepository>()
      ? Get.find<MetadataRepository>()
      : metadataRepo;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    name.dispose();
    super.onClose();
  }

  Future<void> load() async {
    final result = await _repo.allAuthors();
    if (result is Ok<List<MangaAuthor>> && !isClosed) {
      authors = result.value;
      update([bodyId]);
    }
  }

  Future<void> save([String? value]) async {
    final saved = await _repo.setManualAuthor(mangaId, value ?? name.text);
    if (saved.isOk) {
      final refreshed = await _repo.refreshLocalCaches();
      if (refreshed is Err<void>) {
        Fluttertoast.showToast(msg: refreshed.message);
        return;
      }
    }
    _finish(saved);
  }

  Future<void> restore() async {
    _finish(await _repo.restoreAutoRecognition(mangaId));
  }

  void _finish(Result<void> result) {
    if (isClosed) return;
    if (result is Err<void>) {
      Fluttertoast.showToast(msg: result.message);
      return;
    }
    Get.back(result: true);
  }
}
