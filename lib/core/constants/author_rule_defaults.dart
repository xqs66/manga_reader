class AuthorRuleDefaults {
  static const int recognitionVersion = 1;

  // Schema v4 seeded these two rows first, in this order. Keep their primary
  // keys fixed across edits, reordering, fresh installs and v3 upgrades.
  static const int circleAuthorId = 1;
  static const int authorId = 2;

  static const String circleAuthorName = '社团与作者';
  static const String authorName = '作者';

  /// `[社团 (作者)] 书名`，兼容全角括号与多余空格。
  static const String circleAuthorPattern =
      r'^[\[【]\s*(?<circle>[^\[\]【】\(（\)）]+?)\s*[\(（]\s*(?<author>[^\)）]+?)\s*[\)）]\s*[\]】]\s*(?<title>.*)$';

  /// `[作者] 书名`，排除含圆括号的内容，避免把社团规则误匹配成作者。
  static const String authorPattern =
      r'^[\[【]\s*(?<author>[^\]】\(（\)）]+?)\s*[\]】]\s*(?<title>.*)$';
}
