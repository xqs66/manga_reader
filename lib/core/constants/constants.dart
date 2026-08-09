import 'package:manga_reader/core/constants/app_strings.dart';

class Constants {
  static const String selectDirFailed = AppStrings.selectFolderFailed;
  static const String renameFailed = AppStrings.renameFailed;

  static const String tagBeanLifeCycle = 'bean_lifecycle';

  static const String defaultGroupName = AppStrings.defaultGroup;

  static const int defaultImageSpacing = 0;

  static const List<double> grayscaleMatrix = <double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0,      0,      0,      1, 0,
  ];
}
