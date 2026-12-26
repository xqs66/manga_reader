class RecognitionResult {
  final String? author;
  final String? circle;
  final String? title;
  final int? ruleId;
  final String? ruleName;
  final String? error;

  const RecognitionResult({
    this.author,
    this.circle,
    this.title,
    this.ruleId,
    this.ruleName,
    this.error,
  });

  bool get matched => author != null && author!.isNotEmpty && error == null;
}
