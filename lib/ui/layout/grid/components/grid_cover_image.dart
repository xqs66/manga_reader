import 'dart:io';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:manga_reader/core/extensions/widget_ext.dart';
import 'package:manga_reader/ui/layout/grid/components/grid_cover_loading.dart';

/// Shared cover-image widget used by both [MangaGridCard] and
/// [GroupGridCard] preview cells.
///
/// When [url] is non-null, loads via [ExtendedImage.network];
/// otherwise loads from local [path] via [ExtendedImage.file].
class GridCoverImage extends StatelessWidget {
  final String? path;
  final String? url;
  final Map<String, String>? headers;
  final double width;
  final double height;
  final Widget? placeholder;

  const GridCoverImage({
    super.key,
    this.path,
    this.url,
    this.headers,
    required this.width,
    required this.height,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    final cacheWidth = (width * 2.8).ceil();
    final ExtendedImage image;
    if (url != null) {
      image = ExtendedImage.network(
        url!,
        headers: headers,
        fit: BoxFit.cover,
        width: width,
        height: height,
        cacheWidth: cacheWidth,
        clearMemoryCacheIfFailed: true,
        loadStateChanged: _buildLoadState,
      );
    } else if (path == null || path!.isEmpty) {
      return placeholder ?? Container(color: Colors.grey.shade800);
    } else {
      image = ExtendedImage.file(
        File(path!),
        fit: BoxFit.cover,
        width: width,
        height: height,
        cacheWidth: cacheWidth,
        clearMemoryCacheIfFailed: true,
        loadStateChanged: _buildLoadState,
      );
    }
    final position = Scrollable.maybeOf(context)?.position;
    if (position == null) return image;
    return _QueuedCover(
      key: ValueKey((position, image.image)),
      position: position,
      image: image,
    );
  }

  Widget _buildLoadState(ExtendedImageState state) {
    return switch (state.extendedImageLoadState) {
      LoadState.loading => GridCoverLoading(width: width, height: height),
      LoadState.completed => ExtendedRawImage(
        image: state.extendedImageInfo?.image,
        fit: BoxFit.cover,
      ).fadeIn(),
      LoadState.failed => const Icon(
        Icons.broken_image_rounded,
        color: Colors.grey,
      ),
    };
  }
}

class _QueuedCover extends StatefulWidget {
  const _QueuedCover({
    required super.key,
    required this.position,
    required this.image,
  });

  final ScrollPosition position;
  final ExtendedImage image;

  @override
  State<_QueuedCover> createState() => _QueuedCoverState();
}

class _QueuedCoverState extends State<_QueuedCover> {
  static final _queues = Expando<_CoverQueue>();
  late final _queue = _queues[widget.position] ??= _CoverQueue();
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    // ExtendedResizeImage's key includes the decode size. Both file and
    // network providers resolve it synchronously, without starting I/O.
    var synchronous = true;
    widget.image.image.obtainKey(ImageConfiguration.empty).then((key) {
      if (!mounted) return;
      if (imageCache.statusForKey(key).tracked) {
        if (synchronous) {
          _ready = true;
        } else {
          _start();
        }
      } else {
        _queue.add(this);
      }
    });
    synchronous = false;
  }

  @override
  void dispose() {
    if (!_ready) _queue.remove(this);
    super.dispose();
  }

  bool get _visible {
    final box = context.findRenderObject() as RenderBox;
    final viewport = RenderAbstractViewport.of(box);
    final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
    return top < widget.position.viewportDimension && top + box.size.height > 0;
  }

  void _start() => setState(() => _ready = true);

  @override
  Widget build(BuildContext context) => _ready
      ? widget.image
      : GridCoverLoading(
          width: widget.image.width!,
          height: widget.image.height!,
        );
}

// One queue per scroll position. Only queued covers participate in scheduling.
class _CoverQueue {
  static const _perFrame = 3;
  final _pending = <_QueuedCoverState>{};
  bool _scheduled = false;

  void add(_QueuedCoverState cover) {
    _pending.add(cover);
    _schedule();
  }

  void remove(_QueuedCoverState cover) => _pending.remove(cover);

  void _schedule() {
    if (_scheduled || _pending.isEmpty) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback(_drain);
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _drain(Duration _) {
    _scheduled = false;
    if (_pending.isEmpty) return;
    final first = _pending.first;
    if (!first.widget.position.recommendDeferredLoading(first.context)) {
      // Layout has finished, so cached rows above the viewport cannot
      // take the first slots from the covers currently on screen.
      final batch = _pending.where((c) => c._visible).take(_perFrame).toList();
      _pending.removeAll(batch);
      batch.addAll(_pending.take(_perFrame - batch.length));
      for (final cover in batch) {
        _pending.remove(cover);
        cover._start();
      }
    }
    _schedule();
  }
}
