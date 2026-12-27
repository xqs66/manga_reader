import 'dart:io';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:manga_reader/core/extensions/widget_ext.dart';
import 'package:manga_reader/ui/widgets/cover_loading.dart';

/// Shared by grid cards, group previews and list tiles.
/// When [url] is non-null, loads via [ExtendedImage.network];
/// otherwise loads from local [path] via [ExtendedImage.file].
class CoverImage extends StatelessWidget {
  final String? path;
  final String? url;
  final Map<String, String>? headers;
  final double width;
  final double height;
  final Widget? placeholder;
  final bool listTile;

  const CoverImage({
    super.key,
    this.path,
    this.url,
    this.headers,
    required this.width,
    required this.height,
    this.placeholder,
    this.listTile = false,
  });

  @override
  Widget build(BuildContext context) {
    final cacheWidth = (width * (listTile ? 3 : 2.8)).ceil();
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
      return placeholder ??
          Container(width: width, height: height, color: Colors.grey.shade800);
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
      listTile: listTile,
      image: image,
    );
  }

  Widget _buildLoadState(ExtendedImageState state) {
    return switch (state.extendedImageLoadState) {
      LoadState.loading => CoverLoading(
        width: width,
        height: height,
        size: listTile ? 24 : 20,
      ),
      LoadState.completed => ExtendedRawImage(
        image: state.extendedImageInfo?.image,
        fit: BoxFit.cover,
      ).fadeIn(),
      LoadState.failed => Icon(
        Icons.broken_image_rounded,
        color: listTile ? null : Colors.grey,
      ),
    };
  }
}

class _QueuedCover extends StatefulWidget {
  const _QueuedCover({
    required super.key,
    required this.position,
    required this.listTile,
    required this.image,
  });

  final ScrollPosition position;
  final bool listTile;
  final ExtendedImage image;

  @override
  State<_QueuedCover> createState() => _QueuedCoverState();
}

class _QueuedCoverState extends State<_QueuedCover> {
  static final _queues = Expando<_CoverQueue>();
  late final _CoverQueue _queue;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _queue = _queues[widget.position] ??= _CoverQueue(
      widget.listTile ? widget.position : null,
    );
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
      : CoverLoading(
          width: widget.image.width!,
          height: widget.image.height!,
          size: widget.listTile ? 24 : 20,
        );
}

// The queue and its listener share the lifetime of the scroll position.
class _CoverQueue {
  _CoverQueue(this._listPosition) {
    _lastOffset = _listPosition?.pixels ?? 0;
    _listPosition?.addListener(_schedule);
  }

  final ScrollPosition? _listPosition;
  int get _perFrame => _listPosition == null ? 3 : 2;
  late double _lastOffset;
  Duration _lastFrame = Duration.zero;
  Duration _deferUntil = Duration.zero;
  final _pending = <_QueuedCoverState>{};
  bool _scheduled = false;

  void add(_QueuedCoverState cover) {
    _pending.add(cover);
    _schedule();
  }

  void remove(_QueuedCoverState cover) => _pending.remove(cover);

  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback(_drain);
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  // Scrollbar drags can report zero activity velocity. Sample the actual
  // displacement once per frame, including frames with only cached covers.
  bool _fastDrag(Duration now) {
    final position = _listPosition;
    if (position == null) return false;
    final distance = (position.pixels - _lastOffset).abs();
    final elapsed = (now - _lastFrame).inMicroseconds.clamp(8000, 50000);
    _lastOffset = position.pixels;
    _lastFrame = now;
    if (!position.isScrollingNotifier.value) {
      _deferUntil = Duration.zero;
      return false;
    }
    if (distance > 5 * position.viewportDimension * elapsed / 1e6) {
      _deferUntil = now + const Duration(milliseconds: 48);
    }
    return now < _deferUntil;
  }

  void _drain(Duration now) {
    _scheduled = false;
    if (_pending.isEmpty && _listPosition?.hasPixels != true) return;
    final fast = _fastDrag(now);
    if (_pending.isEmpty) return;
    final first = _pending.first;
    if (!fast &&
        !first.widget.position.recommendDeferredLoading(first.context)) {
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
    if (_pending.isNotEmpty) _schedule();
  }
}
