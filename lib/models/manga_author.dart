class MangaAuthor {
  final int id;
  final String name;

  const MangaAuthor({required this.id, required this.name});

  @override
  bool operator ==(Object other) => other is MangaAuthor && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
