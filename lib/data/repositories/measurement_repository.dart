import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../db/app_database.dart';

const _uuid = Uuid();

class MeasurementRepository {
  MeasurementRepository(this.db);
  final AppDatabase db;

  Stream<List<Measurement>> watchByCustomer(String customerId) =>
      (db.select(db.measurements)
            ..where((m) => m.customerId.equals(customerId) & m.deletedAt.isNull())
            ..orderBy([(m) => OrderingTerm.desc(m.takenAt)]))
          .watch();

  Future<Measurement?> getById(String id) =>
      (db.select(db.measurements)..where((m) => m.id.equals(id))).getSingleOrNull();

  Future<Map<String, String>> getValues(String measurementId) async {
    final rows = await (db.select(db.measurementValues)
          ..where((v) => v.measurementId.equals(measurementId) & v.deletedAt.isNull()))
        .get();
    return {for (final r in rows) r.fieldId: r.value};
  }

  Future<String> save({String? id, required String customerId,
      required String templateId, required String label, String? notes,
      required Map<String, String> values}) async {
    final measurementId = id ?? _uuid.v4();
    await db.transaction(() async {
      if (id == null) {
        await db.into(db.measurements).insert(MeasurementsCompanion.insert(
              id: measurementId, customerId: customerId, templateId: templateId,
              label: Value(label), notes: Value(notes),
            ));
      } else {
        await (db.update(db.measurements)..where((m) => m.id.equals(id))).write(
          MeasurementsCompanion(label: Value(label), notes: Value(notes),
              updatedAt: Value(DateTime.now()), syncStatus: const Value('local')),
        );
        await (db.delete(db.measurementValues)
              ..where((v) => v.measurementId.equals(id)))
            .go();
      }
      for (final entry in values.entries) {
        if (entry.value.trim().isEmpty) continue;
        await db.into(db.measurementValues).insert(MeasurementValuesCompanion.insert(
              id: _uuid.v4(), measurementId: measurementId,
              fieldId: entry.key, value: entry.value.trim(),
            ));
      }
    });
    return measurementId;
  }

  Future<void> softDelete(String id) =>
      (db.update(db.measurements)..where((m) => m.id.equals(id))).write(
        MeasurementsCompanion(deletedAt: Value(DateTime.now()),
            updatedAt: Value(DateTime.now()), syncStatus: const Value('local')),
      );
}
