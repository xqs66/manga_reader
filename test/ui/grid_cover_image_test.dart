import 'dart:async';
import 'dart:io';

import 'package:animate_do/animate_do.dart' show FadeIn;
import 'package:extended_image/extended_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/ui/layout/grid/components/grid_cover_image.dart';
import 'package:manga_reader/ui/layout/grid/components/grid_cover_loading.dart';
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

  testWidgets(
    'grid wave dots match the original animation throughout a cycle',
    (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              RepaintBoundary(
                key: ValueKey('original'),
                child: LoadingWidget(width: 100, height: 140, size: 20),
              ),
              RepaintBoundary(child: GridCoverLoading(width: 100, height: 140)),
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
          find.byType(GridCoverLoading),
          matchesReferenceImage(reference),
          reason: 'frame $frame',
        );
        reference.dispose();
        await tester.pump(const Duration(milliseconds: 100));
      }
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
                itemBuilder: (_, i) => GridCoverImage(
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
      expect(
        find.byType(GridCoverLoading, skipOffstage: false),
        findsNWidgets(10),
      );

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
            GridCoverImage(path: 'cover.jpg', width: 100, height: 140),
          ],
        ),
      ),
    );

    final raw = tester.widget<ExtendedRawImage>(find.byType(ExtendedRawImage));
    expect(raw.image, isNotNull);
    expect(raw.fit, BoxFit.cover);
    expect(find.byType(FadeIn), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(GridCoverLoading), findsNothing);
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
          child: GridCoverImage(
            url: url,
            width: 100,
            height: 140,
            placeholder: Text('loading'),
          ),
        ),
      ),
    );
    expect(find.byType(GridCoverLoading), findsOneWidget);
    expect(tester.binding.transientCallbackCount, greaterThan(0));

    final image = await tester.runAsync(() => createTestImage());
    pending.complete(ImageInfo(image: image!));
    await tester.pump();
    expect(find.byType(GridCoverLoading), findsNothing);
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
          child: GridCoverImage(path: 'broken.jpg', width: 100, height: 140),
        ),
      ),
    );
    expect(tester.getSize(find.byType(GridCoverImage)), const Size(100, 140));
    expect(find.byType(GridCoverLoading), findsOneWidget);

    pending.completeError(const FormatException('invalid image'));
    await tester.pump();
    expect(find.byIcon(Icons.broken_image_rounded), findsOneWidget);
    expect(imageCache.containsKey(key), isFalse);
  });
}
