import 'package:flutter/material.dart';

/// Abstract list layout for manga and group folder list views.
///
/// Subclasses provide [itemCount] and [buildItem]; the base class handles
/// [ListView.builder] scrolling.
abstract class ListLayout extends StatelessWidget {
  final ScrollController? scrollController;

  const ListLayout({super.key, this.scrollController});

  int get itemCount;

  double? itemExtentFor(BuildContext context) => null;

  Widget buildItem(BuildContext context, int index);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: const .fromLTRB(16, 4, 16, 18),
      itemCount: itemCount,
      itemExtent: itemExtentFor(context),
      itemBuilder: buildItem,
    );
  }
}
