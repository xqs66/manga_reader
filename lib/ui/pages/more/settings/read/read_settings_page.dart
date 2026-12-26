import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/settings/read_setting.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';
import 'package:manga_reader/ui/widgets/styled_menu.dart';

class ReadSettingsPage extends StatelessWidget {
  final bool isBottomSheet;

  const ReadSettingsPage({super.key, this.isBottomSheet = false});

  static const _modeLabels = {
    ReadingMode.strip: AppStrings.stripMode,
    ReadingMode.singleVertical: AppStrings.topToBottom,
    ReadingMode.singleLTR: AppStrings.leftToRight,
    ReadingMode.singleRTL: AppStrings.rightToLeft,
    ReadingMode.singleVerticalDouble: AppStrings.topToBottomDouble,
    ReadingMode.singleLTRDouble: AppStrings.leftToRightDouble,
    ReadingMode.singleRTLDouble: AppStrings.rightToLeftDouble,
  };

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.readingSettings),
          centerTitle: false,
          automaticallyImplyLeading: !isBottomSheet,
          leading: isBottomSheet
              ? null
              : IconButton(
                  onPressed: Get.back,
                  icon: const AppIcon(AppIcons.back),
                ),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            _buildSectionHeader(AppStrings.readingMode),
            _buildReadingModeCard(),
            const SizedBox(height: 24),
            _buildSectionHeader(AppStrings.display),
            _buildDisplayCard(),
            const SizedBox(height: 24),
            _buildSectionHeader(AppStrings.image),
            _buildImageAdjustmentsCard(),
            const SizedBox(height: 24),
            _buildSectionHeader(AppStrings.read),
            _buildReadingCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF757575),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildReadingModeCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: const Icon(Icons.view_carousel_rounded),
        title: const Text(AppStrings.readingMode),
        trailing: StyledPopupMenu<ReadingMode>(
          items: ReadingMode.values.map((mode) {
            final isCurrent = readSetting.readingMode.value == mode;
            return StyledPopupItem<ReadingMode>(
              value: mode,
              label: _modeLabels[mode]!,
              isSelected: isCurrent,
              onSelected: (m) => readSetting.saveReadingMode(m),
            );
          }).toList(),
          child: Row(
            mainAxisSize: .min,
            children: [
              Text(
                _modeLabels[readSetting.readingMode.value]!,
                style: const TextStyle(fontSize: 14, color: Color(0xFF616161)),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.arrow_drop_down_rounded,
                color: Color(0xFF616161),
              ),
            ],
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: .circular(12)),
      ),
    );
  }

  Widget _buildDisplayCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          _buildImageSpacingSetting(
            title: AppStrings.stripSpacing,
            maxValue: 50,
            displayValue: readSetting.imageSpacing.value,
            value: readSetting.imageSpacing.value.toDouble(),
            onChanged: (value) =>
                readSetting.imageSpacing.value = value.toInt(),
            onChangeEnd: (value) => readSetting.saveImageSpacing(value.toInt()),
          ),
          const Divider(height: 1, indent: 56),
          _buildImageSpacingSetting(
            title: AppStrings.doublePageSpacing,
            maxValue: 60,
            displayValue: readSetting.doublePageSpacing.value,
            value: readSetting.doublePageSpacing.value.toDouble(),
            onChanged: (v) => readSetting.doublePageSpacing.value = v.toInt(),
            onChangeEnd: (v) => readSetting.saveDoublePageSpacing(v.toInt()),
          ),
        ],
      ),
    );
  }

  Widget _buildImageAdjustmentsCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          _buildGrayscleModeSetting(),
          const Divider(height: 1, indent: 56),
          _buildSliderSetting(
            icon: Icons.contrast_rounded,
            label: AppStrings.contrast,
            value: readSetting.contrast.value,
            min: 0.5,
            max: 1.5,
            onChanged: (v) => readSetting.contrast.value = v,
            onChangeEnd: (v) => readSetting.saveContrast(v),
            displayValue: readSetting.contrast.value.toStringAsFixed(2),
            onReset: () => readSetting.saveContrast(1.0),
          ),
          const Divider(height: 1, indent: 56),
          _buildSliderSetting(
            icon: Icons.colorize_rounded,
            label: AppStrings.saturation,
            value: readSetting.saturation.value,
            min: 0,
            max: 2.0,
            onChanged: (v) => readSetting.saturation.value = v,
            onChangeEnd: (v) => readSetting.saveSaturation(v),
            displayValue: readSetting.saturation.value.toStringAsFixed(1),
            onReset: () => readSetting.saveSaturation(1.0),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderSetting({
    required IconData icon,
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
    required ValueChanged<double> onChangeEnd,
    required String displayValue,
    VoidCallback? onReset,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 16),
          Text(label, style: const TextStyle(fontSize: 15)),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              ),
              child: Slider(
                min: min,
                max: max,
                value: value,
                onChanged: onChanged,
                onChangeEnd: onChangeEnd,
              ),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              displayValue,
              textAlign: .center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF616161),
              ),
            ),
          ),
          if (onReset != null)
            IconButton(
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              padding: .zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              tooltip: AppStrings.resetToDefault,
              onPressed: onReset,
            ),
        ],
      ),
    );
  }

  Widget _buildReadingCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          _buildContinueFromLastReadSetting(),
          const Divider(height: 1, indent: 56),
          _buildVolumeKeyNavigation(),
          const Divider(height: 1, indent: 56),
          _buildImmersiveModeSetting(),
        ],
      ),
    );
  }

  Widget _buildContinueFromLastReadSetting() {
    return ListTile(
      leading: const Icon(Icons.history_rounded),
      title: const Text(AppStrings.continueReading),
      // subtitle: const Text('选择是否从上次阅读位置开始', style: TextStyle(fontSize: 13)),
      trailing: StyledPopupMenu<bool>(
        items: [
          StyledPopupItem<bool>(
            value: true,
            label: AppStrings.continueFromLastReadPosition,
            isSelected: readSetting.continueFromLastRead.value,
            onSelected: (_) => readSetting.saveContinueFromLastRead(true),
          ),
          StyledPopupItem<bool>(
            value: false,
            label: AppStrings.startFromBeginning,
            isSelected: !readSetting.continueFromLastRead.value,
            onSelected: (_) => readSetting.saveContinueFromLastRead(false),
          ),
        ],
        child: Row(
          mainAxisSize: .min,
          children: [
            Text(
              readSetting.continueFromLastRead.value
                  ? AppStrings.continueFromLastReadPosition
                  : AppStrings.startFromBeginning,
              style: const TextStyle(fontSize: 14, color: Color(0xFF616161)),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFF616161)),
          ],
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: .circular(12)),
    );
  }

  Widget _buildVolumeKeyNavigation() {
    return SwitchListTile(
      secondary: const Icon(Icons.volume_up_rounded),
      title: const Text(AppStrings.volumeKeyPageTurn),
      subtitle: const Text(AppStrings.volumeKeyPageTurnDesc, style: TextStyle(fontSize: 13)),
      value: readSetting.enableVolumeKeyNavigation.value,
      onChanged: (v) => readSetting.saveEnableVolumeKeyNavigation(v),
      shape: RoundedRectangleBorder(borderRadius: .zero),
    );
  }

  Widget _buildImmersiveModeSetting() {
    return SwitchListTile(
      secondary: const Icon(Icons.fullscreen_rounded),
      title: const Text(AppStrings.immersiveMode),
      subtitle: const Text(AppStrings.immersiveModeDesc, style: TextStyle(fontSize: 13)),
      value: readSetting.enableImmersiveMode.value,
      onChanged: (value) => readSetting.saveEnableImmersiveMode(value),
      shape: RoundedRectangleBorder(borderRadius: .circular(12)),
    );
  }

  Widget _buildImageSpacingSetting({
    required String title,
    required double maxValue,
    required double value,
    required int displayValue,
    required void Function(double)? onChanged,
    void Function(double)? onChangeEnd,
  }) {
    Widget valueText(text) => SizedBox(
      width: 20,
      child: Text(
        text,
        textAlign: .center,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Color(0xFF616161),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        mainAxisSize: .min,
        children: [
          Flexible(
            child: Row(
              mainAxisAlignment: .start,
              children: [
                const Icon(Icons.space_bar_rounded, size: 22),
                const SizedBox(width: 16),
                Text(title, style: TextStyle(fontSize: 15)),
              ],
            ),
          ),
          Row(
            children: [
              valueText('$displayValue'),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 7,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 16,
                    ),
                  ),
                  child: Slider(
                    min: 0,
                    max: maxValue,
                    divisions: maxValue.toInt(),
                    value: value,
                    onChanged: onChanged,
                    onChangeEnd: onChangeEnd,
                  ),
                ),
              ),
              valueText('${maxValue.toInt()}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGrayscleModeSetting() {
    return SwitchListTile(
      secondary: const Icon(Icons.palette_rounded),
      title: const Text(AppStrings.grayscaleMode),
      subtitle: const Text(AppStrings.grayscaleModeDesc, style: TextStyle(fontSize: 13)),
      value: readSetting.enableGrayscaleMode.value,
      onChanged: (value) => readSetting.saveEnableGrayscaleMode(value),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
    );
  }
}
