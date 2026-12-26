class CategoryWorksArgs {
  final String title;
  final int? authorId;
  final bool unidentifiedAuthor;
  final int? tagId;
  final bool untagged;

  const CategoryWorksArgs({
    this.title = '',
    this.authorId,
    this.unidentifiedAuthor = false,
    this.tagId,
    this.untagged = false,
  });

  factory CategoryWorksArgs.from(dynamic arguments) {
    if (arguments is CategoryWorksArgs) return arguments;
    final args = arguments as Map? ?? {};
    return CategoryWorksArgs(
      title: args['title'] as String? ?? '',
      authorId: args['authorId'] as int?,
      unidentifiedAuthor: args['unidentifiedAuthor'] == true,
      tagId: args['tagId'] as int?,
      untagged: args['untagged'] == true,
    );
  }
}
