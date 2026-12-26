class MetadataNames {
  static String normalize(String raw) => raw.trim();

  static String key(String raw) => raw.trim().toLowerCase();

  static bool same(String a, String b) => key(a) == key(b);
}
