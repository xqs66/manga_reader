import 'manga.dart';
import 'manga_id.dart';
import 'result.dart';

/// Each book commits independently. Preserve completed deletions even when
/// another book fails so the UI can keep the failed books available for retry.
class BatchDeleteFailure implements Exception {
  final Set<MangaId> deleted;
  final Map<MangaId, Object> failures;

  BatchDeleteFailure(this.deleted, this.failures);

  @override
  String toString() => 'BatchDeleteFailure($failures)';
}

extension MangaDeletionResult on Result<void> {
  Set<MangaId> deletedIds(Iterable<Manga> requested) => switch (this) {
    Ok() => {for (final manga in requested) manga.id},
    Err(error: BatchDeleteFailure(:final deleted)) => deleted,
    Err() => const <MangaId>{},
  };
}
