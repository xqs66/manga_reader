import 'package:manga_reader/models/manga_metadata.dart';

import 'local_image.dart';
import 'manga_id.dart';

class Manga {
  final MangaId id;
  final String path;
  final String title;
  final int pageCount;
  final int lastReadPage;
  final DateTime? lastReadTime;

  /// Filesystem modified time, recomputed on each scan (not persisted).
  ///
  /// Folder mangas use the directory's own mtime, which only changes when
  /// entries are added, removed or renamed — editing an image in place does not
  /// update it. ZIP/CBZ/EPUB mangas use the archive file's mtime.
  final DateTime? modifiedTime;
  final int size;
  final String groupName;
  final LocalImage cover;
  final MangaMetadata? metadata;

  const Manga({
    required this.id,
    required this.path,
    required this.title,
    required this.size,
    required this.lastReadPage,
    this.lastReadTime,
    this.modifiedTime,
    required this.pageCount,
    required this.groupName,
    required this.cover,
    this.metadata,
  });

  String displayTitle({required bool showOriginalName}) {
    if (showOriginalName) return title;
    final parsed = metadata?.parsedTitle?.trim();
    if (parsed == null || parsed.isEmpty) return title;
    return parsed;
  }

  String? get authorName => metadata?.author?.name;

  bool matchesKeyword(String keyword) {
    final kw = keyword.trim().toLowerCase();
    if (kw.isEmpty) return true;
    if (title.toLowerCase().contains(kw)) return true;
    final parsed = metadata?.parsedTitle;
    if (parsed != null && parsed.toLowerCase().contains(kw)) return true;
    final author = metadata?.author?.name;
    if (author != null && author.toLowerCase().contains(kw)) return true;
    for (final tag in metadata?.tags ?? const []) {
      if (tag.name.toLowerCase().contains(kw)) return true;
    }
    return false;
  }

  Manga copyWith({
    MangaId? id,
    String? path,
    String? title,
    int? pageCount,
    int? size,
    int? lastReadPage,
    DateTime? lastReadTime,
    DateTime? modifiedTime,
    String? groupName,
    LocalImage? cover,
    MangaMetadata? metadata,
    bool clearMetadata = false,
  }) {
    return Manga(
      id: id ?? this.id,
      path: path ?? this.path,
      title: title ?? this.title,
      size: size ?? this.size,
      lastReadPage: lastReadPage ?? this.lastReadPage,
      lastReadTime: lastReadTime ?? this.lastReadTime,
      modifiedTime: modifiedTime ?? this.modifiedTime,
      pageCount: pageCount ?? this.pageCount,
      groupName: groupName ?? this.groupName,
      cover: cover ?? this.cover,
      metadata: clearMetadata ? null : (metadata ?? this.metadata),
    );
  }

  @override
  bool operator ==(Object other) => other is Manga && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
