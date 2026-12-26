import 'package:drift/drift.dart';

@DataClassName('TagRow')
class Tags extends Table {
  @override
  String get tableName => 'tags';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  IntColumn get color => integer()();
}
