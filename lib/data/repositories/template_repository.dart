import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../db/app_database.dart';

const _uuid = Uuid();

List<String> decodeOptions(String? json) =>
    json == null ? const [] : (jsonDecode(json) as List).cast<String>();

class TemplateRepository {
  TemplateRepository(this.db);
  final AppDatabase db;

  Stream<List<MeasurementTemplate>> watchTemplates() =>
      (db.select(db.measurementTemplates)
            ..where((t) => t.deletedAt.isNull() & t.isArchived.equals(false))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .watch();

  Stream<List<TemplateField>> watchFields(String templateId) =>
      _fieldsQuery(templateId).watch();

  Future<List<TemplateField>> getFields(String templateId) =>
      _fieldsQuery(templateId).get();

  SimpleSelectStatement<$TemplateFieldsTable, TemplateField> _fieldsQuery(String templateId) =>
      db.select(db.templateFields)
        ..where((f) => f.templateId.equals(templateId) & f.deletedAt.isNull())
        ..orderBy([(f) => OrderingTerm.asc(f.sortOrder)]);

  Future<String> createTemplate(String name, {String icon = 'shirt'}) async {
    final id = _uuid.v4();
    final q = db.selectOnly(db.measurementTemplates)..addColumns([db.measurementTemplates.sortOrder.max()]);
    final maxOrder = (await q.getSingle()).read(db.measurementTemplates.sortOrder.max());
    await db.into(db.measurementTemplates).insert(MeasurementTemplatesCompanion.insert(
          id: id, name: name, icon: Value(icon), sortOrder: Value((maxOrder ?? -1) + 1),
        ));
    return id;
  }

  Future<void> renameTemplate(String id, String name) =>
      (db.update(db.measurementTemplates)..where((t) => t.id.equals(id))).write(
          MeasurementTemplatesCompanion(name: Value(name),
              updatedAt: Value(DateTime.now()), syncStatus: const Value('local')));

  Future<void> archiveTemplate(String id) =>
      (db.update(db.measurementTemplates)..where((t) => t.id.equals(id))).write(
          MeasurementTemplatesCompanion(isArchived: const Value(true),
              updatedAt: Value(DateTime.now()), syncStatus: const Value('local')));

  Future<String> addField(String templateId, {required String label,
      required String fieldType, String? unit, List<String>? options}) async {
    final id = _uuid.v4();
    final fields = await getFields(templateId);
    final nextOrder = fields.isEmpty ? 0 : fields.last.sortOrder + 1;
    await db.into(db.templateFields).insert(TemplateFieldsCompanion.insert(
          id: id, templateId: templateId, label: label, fieldType: fieldType,
          unit: Value(unit),
          options: Value(options == null ? null : jsonEncode(options)),
          sortOrder: Value(nextOrder),
        ));
    return id;
  }

  Future<void> updateField(String id, {required String label,
      required String fieldType, String? unit, List<String>? options}) =>
      (db.update(db.templateFields)..where((f) => f.id.equals(id))).write(
        TemplateFieldsCompanion(
          label: Value(label), fieldType: Value(fieldType), unit: Value(unit),
          options: Value(options == null ? null : jsonEncode(options)),
          updatedAt: Value(DateTime.now()), syncStatus: const Value('local'),
        ),
      );

  Future<void> deleteField(String id) =>
      (db.update(db.templateFields)..where((f) => f.id.equals(id))).write(
        TemplateFieldsCompanion(deletedAt: Value(DateTime.now()),
            updatedAt: Value(DateTime.now()), syncStatus: const Value('local')),
      );
}
