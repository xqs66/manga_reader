import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/utils/log_util.dart';

import '../../core/constants/constants.dart';

abstract interface class ServiceLifeCircleBean {
  List<ServiceLifeCircleBean> get initDependencies;

  Future<void> initBean();

  Future<void> afterBeanReady();
}

mixin ServiceBeanMixin {
  Future<void> initBean() async {
    try {
      await doInit();
    } catch (e, stackTrace) {
      LogUtil.e(AppStrings.serviceInitError('$runtimeType'), error: e, stackTrace: stackTrace);
    }
  }

  Future<void> afterBeanReady() async {
    try {
      await doAfterReady();
      LogUtil.i(AppStrings.serviceReady('$runtimeType'), tag: Constants.tagBeanLifeCycle);
    } catch (e, stackTrace) {
      LogUtil.e(AppStrings.serviceAfterReadyError('$runtimeType'), error: e, stackTrace: stackTrace);
    }
  }

  Future<void> doInit();

  Future<void> doAfterReady();
}