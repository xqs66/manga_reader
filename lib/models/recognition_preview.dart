class RecognitionPreview {
  final int scanned;
  final int fillable;
  final int changed;
  final int locked;
  final int unmatched;
  final int cleared;

  const RecognitionPreview({
    required this.scanned,
    required this.fillable,
    required this.changed,
    required this.locked,
    required this.unmatched,
    required this.cleared,
  });
}
