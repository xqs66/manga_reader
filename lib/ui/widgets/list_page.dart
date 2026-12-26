import 'package:flutter/material.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';

/// Abstract base for pages that display a scrollable list of sectioned
/// settings/action tiles (EditPage, SettingsPage, MorePage).
abstract class ListPage extends StatelessWidget {
  const ListPage({super.key});

  String get title;

  /// Root tabs keep the large left title; secondary pages use the compact bar.
  bool get largeTitle => false;

  List<Widget> buildItems(BuildContext context);

  Widget sectionHeader(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Builder(
        builder: (context) {
          final mute = Theme.of(context).brightness == Brightness.dark
              ? UiConfig.muteDark
              : UiConfig.mute;
          return Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: mute,
              letterSpacing: 1.6,
            ),
          );
        },
      ),
    );
  }

  Widget section(String title, Widget card) {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [sectionHeader(title), const SizedBox(height: 8), card],
    );
  }

  Widget card(List<Widget> children) {
    return Column(
      children: [
        for (int i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          children[i],
        ],
      ],
    );
  }

  Widget tile({
    required AppIcons icon,
    required String title,
    required String subtitle,
    required Color color,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: SizedBox(
        width: 28,
        child: AppIcon(icon, size: 18, color: UiConfig.primaryColor),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      subtitle: Builder(
        builder: (context) {
          final mute = Theme.of(context).brightness == Brightness.dark
              ? UiConfig.muteDark
              : UiConfig.mute;
          return Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: mute),
          );
        },
      ),
      trailing:
          trailing ??
          (onTap != null
              ? const Text('›', style: TextStyle(fontSize: 18, color: UiConfig.mute))
              : null),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: largeTitle
            ? null
            : IconButton(
                onPressed: () => Navigator.maybePop(context),
                icon: const AppIcon(AppIcons.back),
              ),
        toolbarHeight: largeTitle ? 64 : kToolbarHeight,
        titleSpacing: largeTitle ? 20 : null,
        title: Text(
          title,
          style: (largeTitle ? UiConfig.rootTitleStyle : UiConfig.secondaryTitleStyle)
              .copyWith(color: ink),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
        children: buildItems(context),
      ),
    );
  }
}
