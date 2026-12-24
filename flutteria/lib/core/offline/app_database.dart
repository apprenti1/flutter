import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Table de la file d'envoi (décision 8 : drift).
///
/// Le fichier `app_database.g.dart` est généré par
/// `dart run build_runner build --delete-conflicting-outputs`.
@DataClassName('PendingOpRow')
class PendingOps extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  /// `pending` ou `failed`.
  TextColumn get status => text().withDefault(const Constant('pending'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [PendingOps])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'spotshare'));

  @override
  int get schemaVersion => 1;
}
