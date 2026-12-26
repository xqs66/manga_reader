import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/author_rule.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/ui/pages/more/manage/author_recognition_page_controller.dart';
import 'package:manga_reader/ui/widgets/dialogs/common_dialog.dart';
import 'package:manga_reader/ui/widgets/styled_menu.dart';

class AuthorRecognitionPage extends StatelessWidget {
  const AuthorRecognitionPage({super.key});

  static const _pagePadding = EdgeInsets.fromLTRB(20, 8, 20, 18);
  static const _rowPadding = EdgeInsets.symmetric(vertical: 4);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AuthorRecognitionPageController());
    final state = controller.state;
    final mute = Theme.of(context).brightness == Brightness.dark
        ? UiConfig.muteDark
        : UiConfig.mute;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.authorRecognition),
        actions: [
          IconButton(
            onPressed: () => _editRule(controller),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: GetBuilder<AuthorRecognitionPageController>(
        id: AuthorRecognitionPageController.bodyId,
        builder: (_) {
          return ListView(
            padding: _pagePadding,
            children: [
              Obx(
                () => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(AppStrings.autoRecognizeNew),
                  value: metadataSetting.autoRecognizeNew.value,
                  onChanged: metadataSetting.saveAutoRecognizeNew,
                ),
              ),
              if (controller.backfillSummary != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    controller.backfillSummary!,
                    style: TextStyle(color: mute, fontSize: 13),
                  ),
                ),
              const SizedBox(height: 16),
              const Text(
                AppStrings.recognitionRules,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.recognitionRulesHint,
                style: TextStyle(color: mute, fontSize: 13),
              ),
              const SizedBox(height: 4),
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.rules.length,
                onReorder: controller.reorder,
                itemBuilder: (_, i) {
                  final rule = state.rules[i];
                  return ListTile(
                    key: ValueKey(rule.id),
                    contentPadding: EdgeInsets.zero,
                    title: Text(rule.name),
                    subtitle: Text(
                      rule.pattern,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Switch(
                      value: rule.enabled,
                      onChanged: (v) => controller.setRuleEnabled(rule, v),
                    ),
                    onTap: () => _editRule(controller, rule),
                    onLongPress: () => controller.handleRuleLongPress(rule),
                  );
                },
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    alignment: Alignment.centerLeft,
                  ),
                  onPressed: () => _editRule(controller),
                  child: const Text(AppStrings.addRecognitionRule),
                ),
              ),
              const Divider(height: 24),
              const Text(
                AppStrings.recognitionTest,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextField(
                controller: state.testInput,
                onChanged: (_) => controller.runTest(),
              ),
              const SizedBox(height: 8),
              _buildRulePicker(context, controller),
              if (state.testResult != null) ...[
                const SizedBox(height: 8),
                _resultRow(AppStrings.authors, state.testResult!.author ?? '—'),
                _resultRow(AppStrings.circle, state.testResult!.circle ?? '—'),
                _resultRow(
                  AppStrings.parsedTitle,
                  state.testResult!.title ?? '—',
                ),
                _resultRow(
                  AppStrings.matchedRule,
                  state.testResult!.ruleName ?? '—',
                ),
                if (state.testResult!.error != null)
                  Text(state.testResult!.error!),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _reRecognize(controller),
                child: const Text(AppStrings.reRecognizeExisting),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editRule(
    AuthorRecognitionPageController controller, [
    AuthorRule? rule,
  ]) async {
    final name = TextEditingController(text: rule?.name ?? '');
    final pattern = TextEditingController(text: rule?.pattern ?? '');
    final saved = await Get.dialog<bool>(
      CommonDialog(
        title: rule == null ? AppStrings.addRecognitionRule : AppStrings.edit,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(hintText: AppStrings.ruleName),
            ),
            TextField(
              controller: pattern,
              decoration: const InputDecoration(
                hintText: AppStrings.rulePattern,
              ),
            ),
            if (rule?.isBuiltIn == true)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () async {
                    final ok = await controller.restoreBuiltIn(rule!.id);
                    if (!ok) return;
                    Get.back(result: true);
                  },
                  child: const Text(AppStrings.restoreDefault),
                ),
              ),
          ],
        ),
        onConfirm: () async {
          final ok = await controller.saveRule(
            rule: rule,
            name: name.text,
            pattern: pattern.text,
          );
          if (!ok) return;
          Get.back(result: true);
        },
      ),
    );
    name.dispose();
    pattern.dispose();
    if (saved == true) await controller.afterRuleSaved();
  }

  Future<void> _reRecognize(AuthorRecognitionPageController controller) async {
    final preview = await controller.previewReRecognize();
    if (preview == null) return;
    var overwrite = false;
    final confirmed = await Get.dialog<bool>(
      StatefulBuilder(
        builder: (context, setLocal) {
          return CommonDialog(
            title: AppStrings.reRecognizeAuthors,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _row(AppStrings.scanWorks, preview.scanned),
                _row(AppStrings.fillableAuthors, preview.fillable),
                _row(AppStrings.authorChanged, preview.changed),
                _row(AppStrings.manuallyLocked, preview.locked),
                _row(AppStrings.unmatchedWorks, preview.unmatched),
                if (overwrite) _row(AppStrings.authorsToClear, preview.cleared),
                CheckboxListTile(
                  value: overwrite,
                  onChanged: (v) => setLocal(() => overwrite = v ?? false),
                  title: const Text(AppStrings.updateAutomaticResults),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
            onConfirm: () => Get.back(result: true),
          );
        },
      ),
    );
    if (confirmed == true) {
      await controller.applyReRecognize(overwriteAutomatic: overwrite);
    }
  }

  Widget _row(String label, int count) {
    return Padding(
      padding: _rowPadding,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text('$count'),
        ],
      ),
    );
  }

  Widget _buildRulePicker(
    BuildContext context,
    AuthorRecognitionPageController controller,
  ) {
    final state = controller.state;
    var selectedName = AppStrings.recognitionRules;
    for (final rule in state.rules) {
      if (rule.id == state.testRuleId) selectedName = rule.name;
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return StyledPopupMenu<int>(
      items: [
        StyledPopupItem<int>(
          value: -1,
          label: AppStrings.recognitionRules,
          isSelected: state.testRuleId == null,
          onSelected: (_) => controller.selectTestRule(null),
        ),
        for (final rule in state.rules)
          StyledPopupItem<int>(
            value: rule.id,
            label: rule.name,
            isSelected: state.testRuleId == rule.id,
            onSelected: (id) => controller.selectTestRule(id),
          ),
      ],
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: .circular(12),
          border: Border.all(color: isDark ? UiConfig.lineDark : UiConfig.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                selectedName,
                maxLines: 1,
                overflow: .ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
            ),
            Text(
              '›',
              style: TextStyle(
                fontSize: 18,
                color: isDark ? UiConfig.muteDark : UiConfig.mute,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: _rowPadding,
      child: Row(
        children: [
          SizedBox(width: 72, child: Text(label)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
