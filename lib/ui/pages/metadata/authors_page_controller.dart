import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/models/category_works_args.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/routes/routes.dart';
import 'package:manga_reader/settings/path_setting.dart';
import 'package:manga_reader/ui/pages/metadata/authors_page_state.dart';

class AuthorsPageController extends GetxController {
  final state = AuthorsPageState();
  static const bodyId = 'authorsBodyId';
  static const appBarId = 'authorsAppBarId';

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

  Future<void> load() async {
    final paths = parentPath == null
        ? pathSetting.paths.toList()
        : [parentPath!];
    final authors = await _repo.listAuthors(paths);
    final unidentified = await _repo.unidentifiedCount(paths);
    if (authors is Ok<List<AuthorCount>>) state.authors = authors.value;
    if (unidentified is Ok<int>) state.unidentified = unidentified.value;
    update([bodyId, appBarId]);
  }

  List<AuthorCount> get visibleAuthors {
    final q = state.query.text.trim().toLowerCase();
    final authors = state.authors
        .where((a) => q.isEmpty || a.author.name.toLowerCase().contains(q))
        .toList();
    if (state.sortByCount) {
      authors.sort((a, b) => b.count.compareTo(a.count));
    } else {
      authors.sort(
        (a, b) =>
            a.author.name.toLowerCase().compareTo(b.author.name.toLowerCase()),
      );
    }
    return authors;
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

  void openUnidentified() {
    Get.toNamed(
      Routes.categoryWorks,
      arguments: CategoryWorksArgs(
        parentPath: parentPath,
        unidentifiedAuthor: true,
        title: AppStrings.unidentifiedAuthor,
      ),
    );
  }

  void openAuthor(AuthorCount item) {
    Get.toNamed(
      Routes.categoryWorks,
      arguments: CategoryWorksArgs(
        parentPath: parentPath,
        authorId: item.author.id,
        title: item.author.name,
      ),
    );
  }
}
