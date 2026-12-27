import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/models/result.dart';

const tagPresetColors = <int>[
  0xFF1D9BF0,
  0xFFE85D75,
  0xFFF0A31D,
  0xFF3CB371,
  0xFF7B68EE,
  0xFF20B2AA,
  0xFFCD853F,
  0xFF708090,
];

class TagEditSheetController extends GetxController {
  TagEditSheetController(this.tag);

  static const bodyId = 'tagEditBody';

  final MangaTag? tag;
  late final TextEditingController name;
  late int color;

  MetadataRepository get _repo => Get.isRegistered<MetadataRepository>()
      ? Get.find<MetadataRepository>()
      : metadataRepo;

  @override
  void onInit() {
    super.onInit();
    name = TextEditingController(text: tag?.name ?? '');
    color = tag?.color ?? tagPresetColors.first;
  }

  @override
  void onClose() {
    name.dispose();
    super.onClose();
  }

  void selectColor(int value) {
    color = value;
    update([bodyId]);
  }

  void applyCustomColor(String value) {
    final hex = value.replaceAll('#', '');
    final parsed = int.tryParse(hex, radix: 16);
    if (parsed == null) return;
    color = hex.length <= 6 ? (0xFF000000 | parsed) : parsed;
    update([bodyId]);
  }

  Future<void> save() async {
    final trimmed = name.text.trim();
    if (trimmed.isEmpty) return;
    if (tag == null) {
      final result = await _repo.createTag(trimmed, color);
      if (result is Ok<MangaTag>) Get.back(result: result.value);
      return;
    }
    final result = await _repo.updateTag(tag!.id, name: trimmed, color: color);
    if (result is Ok) {
      Get.back(result: tag!.copyWith(name: trimmed, color: color));
    }
  }
}
