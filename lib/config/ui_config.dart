import 'package:flutter/material.dart';

class UiConfig {
  static const Color primaryColor = Color(0xFF1D9BF0);
  static const Color primarySoft = Color(0xFFE8F5FD);
  static const Color primarySoftDark = Color(0xFF1C3548);
  static const Color bg = Color(0xFFFFFFFF);
  static const Color bgDark = Color(0xFF15202B);
  static const Color ink = Color(0xFF0F1419);
  static const Color inkDark = Color(0xFFE7E9EA);
  static const Color mute = Color(0xFF536471);
  static const Color muteDark = Color(0xFF8B98A5);
  static const Color line = Color(0xFFEFF3F4);
  static const Color lineDark = Color(0xFF38444D);
  static const Color chip = Color(0xFFEFF3F4);
  static const Color chipDark = Color(0xFF22303C);
  static const Color danger = Color(0xFFF4212E);

  static const TextStyle rootTitleStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    height: 1.1,
  );

  static const TextStyle secondaryTitleStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );
  static const double bottomBarHeight = 80;
  static const double popUpMenuHeight = 45;

  ///group header
  static const double groupHeaderHeight = 50;
  static const double groupHeaderPadding = 15;
  static const double groupHeaderRadius = 20;
  static const Color groupHeaderColor = Color(0xB81D9BF0);

  ///read page
  static const double readerTapZoneCenterRatio = 0.6;
  static const double topAreaMenuHeight = 60;
  static const double bottomAreaMenuHeight = 56;
  static const double thumbnailStripHeight = 120;
  static const double thumbnailStripWidth = 80;
  static const double defaultImageContainerRadio = 1.78;
  static final Color readMenuColor = const Color(0xDB000000);
  static const Color readPageForegroundColor = Color(0xFFE0E0E0);
  static const TextStyle readPageTitleStyle = TextStyle(
    color: readPageForegroundColor,
    fontSize: 16,
  );

  ///merge page
  static const double bottomHeightInMergePasge = 65;

  ///grid card
  static const double gridCardTargetWidth = 130;
  static const double gridCardAspectRatio = 1.425;
  static const double gridCardSpacing = 12;
  static const double gridCardPadding = 16;

  ///manga card list tile
  static const double mangaListCardHeight = 100;
  static const double mangaListCardPadding = 0;
  static const double mangaListItemExtent = 108;
  static const TextStyle listTileSubtitleStyle = TextStyle(
    color: mute,
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle mangaCardTitleStyle = TextStyle(
    fontSize: 15,
    fontWeight: .w400,
    height: 1.4,
  );
}
