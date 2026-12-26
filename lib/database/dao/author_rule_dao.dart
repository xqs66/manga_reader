import 'package:drift/drift.dart';
import 'package:manga_reader/core/constants/author_rule_defaults.dart';
import 'package:manga_reader/database/database.dart';

class AuthorRuleDao {
  static Future<List<AuthorRuleRow>> getAll() {
    return (appDb.select(appDb.authorRules)
          ..orderBy([(t) => OrderingTerm.asc(t.priority)]))
        .get();
  }

  static Future<AuthorRuleRow?> getById(int id) {
    return (appDb.select(appDb.authorRules)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  static Future<int> insert({
    required String name,
    required String pattern,
    required int priority,
    bool enabled = true,
  }) {
    return appDb.into(appDb.authorRules).insert(
          AuthorRulesCompanion.insert(
            name: name,
            pattern: pattern,
            priority: priority,
            enabled: Value(enabled),
          ),
        );
  }

  static Future<void> updateRule(
    int id, {
    String? name,
    String? pattern,
    int? priority,
    bool? enabled,
  }) {
    return (appDb.update(appDb.authorRules)..where((t) => t.id.equals(id)))
        .write(
      AuthorRulesCompanion(
        name: name == null ? const Value.absent() : Value(name),
        pattern: pattern == null ? const Value.absent() : Value(pattern),
        priority: priority == null ? const Value.absent() : Value(priority),
        enabled: enabled == null ? const Value.absent() : Value(enabled),
      ),
    );
  }

  static Future<void> deleteRule(int id) {
    return (appDb.delete(appDb.authorRules)..where((t) => t.id.equals(id))).go();
  }

  static Future<void> reorder(List<int> orderedIds) {
    return appDb.transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        await updateRule(orderedIds[i], priority: i + 1);
      }
    });
  }

  static Future<void> restoreBuiltIn(int id) async {
    final row = await getById(id);
    if (row == null || !row.isBuiltIn) return;
    final isCircle = switch (row.id) {
      AuthorRuleDefaults.circleAuthorId => true,
      AuthorRuleDefaults.authorId => false,
      _ => throw StateError('未知内置规则'),
    };
    await updateRule(
      id,
      name: isCircle
          ? AuthorRuleDefaults.circleAuthorName
          : AuthorRuleDefaults.authorName,
      pattern: isCircle
          ? AuthorRuleDefaults.circleAuthorPattern
          : AuthorRuleDefaults.authorPattern,
      enabled: true,
    );
  }

  static Future<int> nextPriority() async {
    final rows = await getAll();
    if (rows.isEmpty) return 1;
    return rows.last.priority + 1;
  }
}
