import 'package:manga_reader/core/enums/author_source.dart';
import 'package:manga_reader/models/manga_author.dart';
import 'package:manga_reader/models/manga_tag.dart';

class MangaMetadata {
  final MangaAuthor? author;
  final List<MangaTag> tags;
  final String? circle;
  final String? parsedTitle;
  final AuthorSource authorSource;
  final int? matchedRuleId;
  final String? matchedRuleName;
  final int recognitionVersion;

  const MangaMetadata({
    this.author,
    this.tags = const [],
    this.circle,
    this.parsedTitle,
    this.authorSource = AuthorSource.unrecognized,
    this.matchedRuleId,
    this.matchedRuleName,
    this.recognitionVersion = 0,
  });

  MangaMetadata copyWith({
    MangaAuthor? author,
    bool clearAuthor = false,
    List<MangaTag>? tags,
    String? circle,
    bool clearCircle = false,
    String? parsedTitle,
    bool clearParsedTitle = false,
    AuthorSource? authorSource,
    int? matchedRuleId,
    bool clearMatchedRule = false,
    String? matchedRuleName,
    int? recognitionVersion,
  }) {
    return MangaMetadata(
      author: clearAuthor ? null : (author ?? this.author),
      tags: tags ?? this.tags,
      circle: clearCircle ? null : (circle ?? this.circle),
      parsedTitle: clearParsedTitle ? null : (parsedTitle ?? this.parsedTitle),
      authorSource: authorSource ?? this.authorSource,
      matchedRuleId: clearMatchedRule ? null : (matchedRuleId ?? this.matchedRuleId),
      matchedRuleName:
          clearMatchedRule ? null : (matchedRuleName ?? this.matchedRuleName),
      recognitionVersion: recognitionVersion ?? this.recognitionVersion,
    );
  }
}
