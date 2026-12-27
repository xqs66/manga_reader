import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/manga_repository.dart';
import 'package:manga_reader/core/utils/file_util.dart';
import 'package:manga_reader/core/utils/log_util.dart';
import 'package:manga_reader/settings/path_setting.dart';
import 'package:manga_reader/ui/widgets/dialogs/loading_dialog.dart';

class PathManagePageController extends GetxController {
  MangaRepository get _repo => Get.find<MangaRepository>();

  int mangaCount(String path) => _repo.cachedMangaCount(path);

  Future<void> handleAddPath() async {
    final dir = await FileUtil.selectDir();
    if (dir == null) return;
    try {
      await runWithLoading(() => pathSetting.addPath(dir.path));
    } catch (error) {
      LogUtil.e(AppStrings.loadMangasFailed, error: error);
      Fluttertoast.showToast(msg: AppStrings.loadMangasFailed);
    }
  }

  void handleRemovePath(String path) => pathSetting.removePath(path);
}
