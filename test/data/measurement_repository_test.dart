import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tailr/data/db/app_database.dart';
import 'package:tailr/data/db/seed.dart';
import 'package:tailr/data/repositories/customer_repository.dart';
import 'package:tailr/data/repositories/measurement_repository.dart';
import 'package:tailr/data/repositories/template_repository.dart';

void main() {
  late AppDatabase db;
  late MeasurementRepository repo;
  late String customerId;
  late String templateId;
  late List<String> fieldIds;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await seedDefaultTemplates(db);
    repo = MeasurementRepository(db);
    customerId = await CustomerRepository(db).create(name: 'A', phone: '1');
    final templates = await TemplateRepository(db).watchTemplates().first;
    templateId = templates.first.id;
    fieldIds = (await TemplateRepository(db).getFields(templateId))
        .map((f) => f.id).toList();
  });
  tearDown(() => db.close());

  test('save and reload values', () async {
    final id = await repo.save(
      customerId: customerId, templateId: templateId, label: 'Eid suit',
      values: {fieldIds[0]: '42', fieldIds[1]: '18.5', fieldIds[2]: ''},
    );
    final values = await repo.getValues(id);
    expect(values, {fieldIds[0]: '42', fieldIds[1]: '18.5'}); // empty skipped
    expect((await repo.watchByCustomer(customerId).first).single.label, 'Eid suit');
  });

  test('update replaces values', () async {
    final id = await repo.save(customerId: customerId, templateId: templateId,
        label: 'x', values: {fieldIds[0]: '40'});
    await repo.save(id: id, customerId: customerId, templateId: templateId,
        label: 'x2', values: {fieldIds[0]: '41'});
    expect(await repo.getValues(id), {fieldIds[0]: '41'});
    final all = await repo.watchByCustomer(customerId).first;
    expect(all.single.label, 'x2');
  });
}
