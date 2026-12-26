import 'package:drift/drift.dart';

@DataClassName('AuthorRuleRow')
class AuthorRules extends Table {
  @override
  String get tableName => 'author_rules';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  TextColumn get pattern => text()();

  IntColumn get priority => integer()();

  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  BoolColumn get isBuiltIn => boolean().withDefault(const Constant(false))();
}
