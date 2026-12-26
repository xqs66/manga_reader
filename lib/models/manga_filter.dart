enum TagMatchMode { any, all }

class MangaFilter {
  final int? authorId;
  final bool unidentifiedAuthor;
  final Set<int> tagIds;
  final TagMatchMode tagMatchMode;
  final bool untagged;

  const MangaFilter({
    this.authorId,
    this.unidentifiedAuthor = false,
    this.tagIds = const {},
    this.tagMatchMode = TagMatchMode.any,
    this.untagged = false,
  });

  bool get isEmpty =>
      authorId == null &&
      !unidentifiedAuthor &&
      tagIds.isEmpty &&
      !untagged;

  MangaFilter copyWith({
    int? authorId,
    bool clearAuthor = false,
    bool? unidentifiedAuthor,
    Set<int>? tagIds,
    TagMatchMode? tagMatchMode,
    bool? untagged,
  }) {
    return MangaFilter(
      authorId: clearAuthor ? null : (authorId ?? this.authorId),
      unidentifiedAuthor: unidentifiedAuthor ?? this.unidentifiedAuthor,
      tagIds: tagIds ?? this.tagIds,
      tagMatchMode: tagMatchMode ?? this.tagMatchMode,
      untagged: untagged ?? this.untagged,
    );
  }
}
