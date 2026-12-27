import 'package:fluttertoast/fluttertoast.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/utils/file_util.dart';
import 'package:manga_reader/core/utils/log_util.dart';
import 'package:manga_reader/settings/path_setting.dart';
import 'package:manga_reader/ui/widgets/dialogs/loading_dialog.dart';

Future<void> pickMangaDirectory() async {
  final dir = await FileUtil.selectDir();
  if (dir == null) return;
  try {
    await runWithLoading(() => pathSetting.addPath(dir.path));
  } catch (error) {
    LogUtil.e(AppStrings.loadMangasFailed, error: error);
    Fluttertoast.showToast(msg: AppStrings.loadMangasFailed);
  }
}
