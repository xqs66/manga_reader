import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/models/author_rule.dart';
import 'package:manga_reader/models/recognition_preview.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/ui/pages/more/manage/author_recognition_page_state.dart';

class AuthorRecognitionPageController extends GetxController {
  final state = AuthorRecognitionPageState();
  static const bodyId = 'authorRecognitionBodyId';

  MetadataRepository get _repo => Get.isRegistered<MetadataRepository>()
      ? Get.find<MetadataRepository>()
      : metadataRepo;

  String? get backfillSummary => _repo.lastBackfillSummary.value;

  @override
  void onInit() {
    super.onInit();
    _repo.lastBackfillSummary.addListener(_onBackfillSummary);
  }

  @override
  void onReady() {
    super.onReady();
    load();
  }

  @override
  void onClose() {
    _repo.lastBackfillSummary.removeListener(_onBackfillSummary);
    state.testInput.dispose();
    super.onClose();
  }

  void _onBackfillSummary() {
    if (!isClosed) update([bodyId]);
  }

  Future<void> load() async {
    final result = await _repo.listRules();
    if (result is Ok<List<AuthorRule>>) {
      state.rules = result.value;
      update([bodyId]);
      await runTest();
    }
  }

  Future<void> runTest() async {
    final result = await _repo.testRule(
      input: state.testInput.text,
      rules: state.rules,
      onlyRuleId: state.testRuleId,
    );
    final value = result.okValue;
    if (value == null) return;
    state.testResult = value;
    update([bodyId]);
  }

  void selectTestRule(int? ruleId) {
    state.testRuleId = ruleId;
    runTest();
    update([bodyId]);
  }

  String? validatePattern(String pattern) => _repo.validateRulePattern(pattern);

  Future<bool> restoreBuiltIn(int id) async {
    final result = await _repo.restoreBuiltInRule(id);
    if (result is Err) {
      Fluttertoast.showToast(msg: result.message);
      return false;
    }
    return true;
  }

  Future<bool> saveRule({
    AuthorRule? rule,
    required String name,
    required String pattern,
  }) async {
    final error = validatePattern(pattern);
    if (error != null) {
      Fluttertoast.showToast(msg: error);
      return false;
    }
    final result = rule == null
        ? await _repo.createRule(name, pattern)
        : await _repo.updateRule(rule.id, name: name, pattern: pattern);
    if (result is Err) {
      Fluttertoast.showToast(msg: result.message);
      return false;
    }
    return true;
  }

  Future<void> afterRuleSaved() async {
    Fluttertoast.showToast(msg: AppStrings.ruleSavedNeedReRecognize);
    await load();
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex--;
    final next = [...state.rules];
    final item = next.removeAt(oldIndex);
    next.insert(newIndex, item);
    state.rules = next;
    update([bodyId]);
    await _repo.reorderRules(next.map((e) => e.id).toList());
  }

  Future<void> setRuleEnabled(AuthorRule rule, bool enabled) async {
    await _repo.updateRule(rule.id, enabled: enabled);
    await load();
  }

  Future<void> handleRuleLongPress(AuthorRule rule) async {
    final result = rule.isBuiltIn
        ? await _repo.restoreBuiltInRule(rule.id)
        : await _repo.deleteRule(rule.id);
    if (result is Err) {
      Fluttertoast.showToast(msg: result.message);
      return;
    }
    Fluttertoast.showToast(msg: AppStrings.ruleSavedNeedReRecognize);
    await load();
  }

  Future<RecognitionPreview?> previewReRecognize() async {
    final result = await _repo.previewReRecognize();
    final preview = result.okValue;
    if (preview == null) {
      Fluttertoast.showToast(msg: result.errMessage!);
      return null;
    }
    return preview;
  }

  Future<void> applyReRecognize({required bool overwriteAutomatic}) async {
    final applied = await _repo.applyReRecognize(
      overwriteAutomatic: overwriteAutomatic,
    );
    Fluttertoast.showToast(msg: applied.errMessage ?? AppStrings.confirmApply);
  }
}
