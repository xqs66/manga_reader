import 'dart:async';
import 'dart:io';

import 'package:animate_do/animate_do.dart' show FadeIn;
import 'package:extended_image/extended_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/ui/widgets/cover_image.dart';
import 'package:manga_reader/ui/widgets/cover_loading.dart';
import 'package:manga_reader/ui/widgets/loading_widget.dart';

class _TestPhysics extends ScrollPhysics {
  const _TestPhysics(this.deferred, {super.parent});

  final ValueNotifier<bool> deferred;

  @override
  _TestPhysics applyTo(ScrollPhysics? ancestor) =>
      _TestPhysics(deferred, parent: buildParent(ancestor));

  @override
  bool recommendDeferredLoading(
    double velocity,
    ScrollMetrics metrics,
    BuildContext context,
  ) => deferred.value;
}

void main() {
  tearDown(() => imageCache.clear());

  testWidgets('missing covers preserve the list column width', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Row(
          children: [CoverImage(width: 54, height: 76, listTile: true)],
        ),
      ),
    );
    expect(tester.getSize(find.byType(CoverImage)), const Size(54, 76));
  });

  for (final size in [20.0, 24.0]) {
    testWidgets(
      '$size dp wave dots match the original animation throughout a cycle',
      (tester) async {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                RepaintBoundary(
                  key: const ValueKey('original'),
                  child: LoadingWidget(width: 100, height: 140, size: size),
                ),
                RepaintBoundary(
                  child: CoverLoading(width: 100, height: 140, size: size),
                ),
              ],
            ),
          ),
        );
        final original = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('original')),
        );
        for (var frame = 0; frame <= 12; frame++) {
          final reference = original.toImageSync();
          await expectLater(
            find.byType(CoverLoading),
            matchesReferenceImage(reference),
            reason: 'frame $frame',
          );
          reference.dispose();
          await tester.pump(const Duration(milliseconds: 100));
        }
      },
    );
  }

  testWidgets(
    'list defers uncached covers during fast drags even with zero velocity',
    (tester) async {
      final deferred = ValueNotifier(true);
      final scroll = ScrollController();
      addTearDown(deferred.dispose);
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              height: 300,
              child: ListView.builder(
                controller: scroll,
                physics: _TestPhysics(deferred),
                cacheExtent: 500,
                itemExtent: 100,
                itemCount: 10,
                itemBuilder: (_, i) => CoverImage(
                  key: ValueKey(i),
                  listTile: true,
                  path: '$i.jpg',
                  width: 54,
                  height: 76,
                ),
              ),
            ),
          ),
        ),
      );
      final images = find.byType(ExtendedImage, skipOffstage: false);
      final drag = scroll.position.drag(
        DragStartDetails(globalPosition: Offset.zero),
        () {},
      );
      deferred.value = false;
      for (var i = 0; i < 4; i++) {
        drag.update(
          DragUpdateDetails(
            globalPosition: Offset.zero,
            delta: const Offset(0, -100),
            primaryDelta: -100,
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(images, findsNothing);
      expect(scroll.offset, 400);
      for (var i = 0; i < 10; i++) {
        final provider = ExtendedImage.file(
          File('$i.jpg'),
          cacheWidth: 162,
        ).image;
        final key = await provider.obtainKey(ImageConfiguration.empty);
        imageCache.putIfAbsent(
          key,
          () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
        );
      }
      // Holding the thumb still should resume work even before lifting it.
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      expect(images, findsNWidgets(2));
      for (final i in [4, 5]) {
        expect(
          find.descendant(of: find.byKey(ValueKey(i)), matching: images),
          findsOneWidget,
        );
      }
      drag.cancel();
      await tester.pump();
      expect(images, findsNWidgets(4));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );

  testWidgets(
    'defers fast scroll, then starts visible covers first in batches',
    (tester) async {
      final deferred = ValueNotifier(true);
      final scroll = ScrollController();
      addTearDown(deferred.dispose);
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              height: 300,
              child: ListView.builder(
                controller: scroll,
                physics: _TestPhysics(deferred),
                cacheExtent: 500,
                itemExtent: 100,
                itemCount: 10,
                itemBuilder: (_, i) => CoverImage(
                  key: ValueKey(i),
                  path: '$i.jpg',
                  width: 100,
                  height: 100,
                ),
              ),
            ),
          ),
        ),
      );
      final images = find.byType(ExtendedImage, skipOffstage: false);
      // The original visible row must lose priority while loading is paused.
      scroll.jumpTo(400);
      await tester.pump();
      expect(images, findsNothing);
      expect(find.byType(CoverLoading, skipOffstage: false), findsNWidgets(10));

      // Supply streams after the misses are queued so no real files are read.
      for (var i = 0; i < 10; i++) {
        final provider = ExtendedImage.file(
          File('$i.jpg'),
          cacheWidth: 280,
        ).image;
        final key = await provider.obtainKey(ImageConfiguration.empty);
        imageCache.putIfAbsent(
          key,
          () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
        );
      }
      deferred.value = false;
      await tester.pump();
      await tester.pump();
      expect(images, findsNWidgets(3));
      for (final i in [4, 5, 6]) {
        expect(
          find.descendant(of: find.byKey(ValueKey(i)), matching: images),
          findsOneWidget,
        );
      }
      await tester.pump();
      expect(images, findsNWidgets(6));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );

  testWidgets('cached local covers bypass the queue and still fade in', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.resetDevicePixelRatio);
    final provider = ExtendedImage.file(
      File('cover.jpg'),
      cacheWidth: 280,
    ).image;
    final key = await provider.obtainKey(ImageConfiguration.empty);
    final image = await tester.runAsync(() => createTestImage());
    imageCache.putIfAbsent(
      key,
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: image!)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ListView(
          children: const [
            CoverImage(path: 'cover.jpg', width: 100, height: 140),
          ],
        ),
      ),
    );

    final raw = tester.widget<ExtendedRawImage>(find.byType(ExtendedRawImage));
    expect(raw.image, isNotNull);
    expect(raw.fit, BoxFit.cover);
    expect(find.byType(FadeIn), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(CoverLoading), findsNothing);
  });

  testWidgets('network covers keep the loading animation and fade in', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetDevicePixelRatio);
    const url = 'https://example.invalid/cover.jpg';
    final provider = ExtendedImage.network(url, cacheWidth: 280).image;
    final key = await provider.obtainKey(ImageConfiguration.empty);
    final pending = Completer<ImageInfo>();
    imageCache.putIfAbsent(
      key,
      () => OneFrameImageStreamCompleter(pending.future),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: CoverImage(
            url: url,
            width: 100,
            height: 140,
            placeholder: Text('loading'),
          ),
        ),
      ),
    );
    expect(find.byType(CoverLoading), findsOneWidget);
    expect(tester.binding.transientCallbackCount, greaterThan(0));

    final image = await tester.runAsync(() => createTestImage());
    pending.complete(ImageInfo(image: image!));
    await tester.pump();
    expect(find.byType(CoverLoading), findsNothing);
    expect(find.byType(ExtendedRawImage), findsOneWidget);
    expect(find.byType(FadeIn), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('failed covers show an error and allow a later retry', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    final provider = ExtendedImage.file(
      File('broken.jpg'),
      cacheWidth: 280,
    ).image;
    final key = await provider.obtainKey(ImageConfiguration.empty);
    final pending = Completer<ImageInfo>();
    imageCache.putIfAbsent(
      key,
      () => OneFrameImageStreamCompleter(pending.future),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: CoverImage(path: 'broken.jpg', width: 100, height: 140),
        ),
      ),
    );
    expect(tester.getSize(find.byType(CoverImage)), const Size(100, 140));
    expect(find.byType(CoverLoading), findsOneWidget);

    pending.completeError(const FormatException('invalid image'));
    await tester.pump();
    expect(find.byIcon(Icons.broken_image_rounded), findsOneWidget);
    expect(imageCache.containsKey(key), isFalse);
  });
}
