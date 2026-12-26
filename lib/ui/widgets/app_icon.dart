import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum AppIcons {
  back,
  search,
  sort,
  more,
  moreHoriz,
  close,
  check,
  pencil,
  books,
  merge,
  archive,
  folder,
  grid,
  trash,
  history,
  chart,
  settings,
  sun,
  book,
  computer,
  info,
  sliders,
  list,
  wifi,
  share,
}

class AppIcon extends StatelessWidget {
  final AppIcons icon;
  final double? size;
  final Color? color;

  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final resolvedSize = size ?? theme.size ?? 18;
    final resolved = color ?? theme.color ?? Colors.black;
    return SvgPicture.asset(
      'assets/icons/${_fileName(icon)}.svg',
      width: resolvedSize,
      height: resolvedSize,
      colorFilter: ColorFilter.mode(resolved, BlendMode.srcIn),
    );
  }

  static String _fileName(AppIcons icon) => switch (icon) {
    AppIcons.moreHoriz => 'more_horiz',
    _ => icon.name,
  };
}
