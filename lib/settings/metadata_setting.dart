import 'package:get/get.dart';
import 'package:manga_reader/service/base/config_bean.dart';
import 'package:manga_reader/service/base/service_lifecircle_bean.dart';
import 'package:manga_reader/service/storage_service.dart';

MetadataSetting metadataSetting = MetadataSetting();

enum MangaTitleMode { parsed, original }

class MetadataSetting extends ConfigBean with ServiceBeanMixin {
  late final RxBool autoRecognizeNew;
  late final Rx<MangaTitleMode> titleMode;
  late final RxBool showAuthor;
  late final RxBool showListTags;
  late bool historicalBackfillCompleted;

  @override
  List<ServiceLifeCircleBean> get initDependencies => [storageService];

  @override
  Future<void> doInit() async {
    await applySavedConfigs();
  }

  @override
  Future<void> doAfterReady() async {}

  Future<void> applySavedConfigs() async {
    autoRecognizeNew =
        (storageService.read<bool>(MetadataSettingKeys.autoRecognizeNew) ?? true)
            .obs;
    final titleIndex =
        storageService.read<int>(MetadataSettingKeys.titleMode) ?? 0;
    titleMode = MangaTitleMode
        .values[titleIndex.clamp(0, MangaTitleMode.values.length - 1)]
        .obs;
    showAuthor =
        (storageService.read<bool>(MetadataSettingKeys.showAuthor) ?? true).obs;
    showListTags =
        (storageService.read<bool>(MetadataSettingKeys.showListTags) ?? true)
            .obs;
    historicalBackfillCompleted = storageService
            .read<bool>(MetadataSettingKeys.historicalBackfillCompleted) ??
        false;
  }

  bool get showOriginalName => titleMode.value == MangaTitleMode.original;

  Future<void> saveAutoRecognizeNew(bool value) async {
    autoRecognizeNew.value = value;
    await saveConfig(MetadataSettingKeys.autoRecognizeNew, value);
  }

  Future<void> saveTitleMode(MangaTitleMode value) async {
    titleMode.value = value;
    await saveConfig(MetadataSettingKeys.titleMode, value.index);
  }

  Future<void> saveShowAuthor(bool value) async {
    showAuthor.value = value;
    await saveConfig(MetadataSettingKeys.showAuthor, value);
  }

  Future<void> saveShowListTags(bool value) async {
    showListTags.value = value;
    await saveConfig(MetadataSettingKeys.showListTags, value);
  }

  Future<void> saveHistoricalBackfillCompleted(bool value) async {
    historicalBackfillCompleted = value;
    await saveConfig(MetadataSettingKeys.historicalBackfillCompleted, value);
  }
}

class MetadataSettingKeys {
  static const autoRecognizeNew = 'autoRecognizeNew';
  static const titleMode = 'mangaTitleMode';
  static const showAuthor = 'showMangaAuthor';
  static const showListTags = 'showListTags';
  static const historicalBackfillCompleted = 'historicalBackfillCompleted';
}
