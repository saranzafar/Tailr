import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Customers,
  MeasurementTemplates,
  TemplateFields,
  Measurements,
  MeasurementValues,
  Orders,
  OrderEvents,
  CustomerPreferences,
])
class AppDatabase extends _$AppDatabase {
  // `closeStreamsSynchronously: true` makes drift stop query streams the
  // moment their last listener detaches (e.g. when a widget test's
  // ProviderScope is torn down and `db.close()` runs) instead of waiting one
  // event-loop turn — avoiding "A Timer is still pending" test failures.
  AppDatabase(QueryExecutor e)
      : super(DatabaseConnection(e, closeStreamsSynchronously: true));

  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'tailr'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
