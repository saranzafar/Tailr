import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tailr/data/db/app_database.dart';
import 'package:tailr/data/repositories/template_repository.dart';

void main() {
  late AppDatabase db;
  late TemplateRepository repo;
  setUp(() { db = AppDatabase(NativeDatabase.memory()); repo = TemplateRepository(db); });
  tearDown(() => db.close());

  test('create template, add/edit/delete fields', () async {
    final id = await repo.createTemplate('Kurta');
    var fields = await repo.getFields(id);
    expect(fields, isEmpty);
    final f1 = await repo.addField(id, label: 'Chest', fieldType: 'number', unit: 'in');
    await repo.addField(id, label: 'Style', fieldType: 'dropdown', options: ['A', 'B']);
    fields = await repo.getFields(id);
    expect(fields.length, 2);
    expect(fields[0].label, 'Chest');
    expect(decodeOptions(fields[1].options), ['A', 'B']);
    await repo.updateField(f1, label: 'Chest Size', fieldType: 'number', unit: 'in');
    expect((await repo.getFields(id))[0].label, 'Chest Size');
    await repo.deleteField(f1);
    expect((await repo.getFields(id)).length, 1);
    await repo.archiveTemplate(id);
    expect(await repo.watchTemplates().first, isEmpty);
  });
}
