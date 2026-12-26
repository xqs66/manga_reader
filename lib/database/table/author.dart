import 'package:drift/drift.dart';

@DataClassName('AuthorRow')
class Authors extends Table {
  @override
  String get tableName => 'authors';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();
}
