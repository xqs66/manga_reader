import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/models/category_works_args.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/settings/path_setting.dart';
import 'package:manga_reader/ui/pages/metadata/tags_page_state.dart';
import 'package:manga_reader/ui/widgets/sheets/tag_edit_sheet.dart';

class TagsPageController extends GetxController {
  final state = TagsPageState();
  static const bodyId = 'tagsBodyId';
  static const appBarId = 'tagsAppBarId';

  MetadataRepository get _repo => Get.isRegistered<MetadataRepository>()
      ? Get.find<MetadataRepository>()
      : metadataRepo;

  late final String? parentPath;

  @override
  void onInit() {
    super.onInit();
    parentPath = Get.arguments as String?;
  }

  @override
  void onReady() {
    super.onReady();
    load();
  }

  @override
  void onClose() {
    state.query.dispose();
    super.onClose();
  }

  int _loadVersion = 0;

  void toggleManagement() {
    state.managing = !state.managing;
    state.tags = [];
    update([bodyId, appBarId]);
    load();
  }

  Future<void> load() async {
    final paths = parentPath == null
        ? pathSetting.paths.toList()
        : [parentPath!];
    final version = ++_loadVersion;
    final tags = await _repo.listTags(
      state.managing ? pathSetting.paths.toList() : paths,
      includeUnused: state.managing,
    );
    final untagged = await _repo.untaggedCount(paths);
    if (version != _loadVersion || isClosed) return;
    if (tags is Ok<List<TagCount>>) state.tags = tags.value;
    if (untagged is Ok<int>) state.untagged = untagged.value;
    update([bodyId, appBarId]);
  }

  List<TagCount> get visibleTags {
    final q = state.query.text.trim().toLowerCase();
    final tags = state.tags
        .where((t) => q.isEmpty || t.tag.name.toLowerCase().contains(q))
        .toList();
    if (state.sortByCount) {
      tags.sort((a, b) => b.count.compareTo(a.count));
    } else {
      tags.sort((a, b) => a.tag.name.compareTo(b.tag.name));
    }
    return tags;
  }

  void onQueryChanged() => update([bodyId]);

  void toggleSearch() {
    state.searching = !state.searching;
    if (!state.searching) state.query.clear();
    update([bodyId, appBarId]);
  }

  void toggleSort() {
    state.sortByCount = !state.sortByCount;
    update([bodyId]);
  }

  Future<void> createTag() async {
    final created = await TagEditSheet.show();
    if (created != null) await load();
  }

  Future<void> renameTag(TagCount item) async {
    await TagEditSheet.show(tag: item.tag);
    await load();
  }

  Future<void> deleteTag(TagCount item) async {
    await _repo.deleteTag(item.tag.id);
    Get.back();
    await load();
  }

  void openUntagged() {
    Get.toNamed(
      Routes.categoryWorks,
      arguments: CategoryWorksArgs(
        parentPath: parentPath,
        untagged: true,
        title: AppStrings.untagged,
      ),
    );
  }

  void openTag(TagCount item) {
    Get.toNamed(
      Routes.categoryWorks,
      arguments: CategoryWorksArgs(
        parentPath: parentPath,
        tagId: item.tag.id,
        title: item.tag.name,
      ),
    );
  }
}
