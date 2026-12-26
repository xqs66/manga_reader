class AuthorRule {
  final int id;
  final String name;
  final String pattern;
  final int priority;
  final bool enabled;
  final bool isBuiltIn;

  const AuthorRule({
    required this.id,
    required this.name,
    required this.pattern,
    required this.priority,
    required this.enabled,
    required this.isBuiltIn,
  });

  AuthorRule copyWith({
    int? id,
    String? name,
    String? pattern,
    int? priority,
    bool? enabled,
    bool? isBuiltIn,
  }) {
    return AuthorRule(
      id: id ?? this.id,
      name: name ?? this.name,
      pattern: pattern ?? this.pattern,
      priority: priority ?? this.priority,
      enabled: enabled ?? this.enabled,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    );
  }
}
