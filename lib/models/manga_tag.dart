class MangaTag {
  final int id;
  final String name;
  final int color;

  const MangaTag({
    required this.id,
    required this.name,
    required this.color,
  });

  MangaTag copyWith({int? id, String? name, int? color}) {
    return MangaTag(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
    );
  }

  @override
  bool operator ==(Object other) => other is MangaTag && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
