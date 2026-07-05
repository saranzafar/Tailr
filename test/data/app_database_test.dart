import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tailr/data/db/app_database.dart';
import 'package:tailr/data/db/seed.dart';

AppDatabase testDb() => AppDatabase(NativeDatabase.memory());

void main() {
  test('schema creates and seeds 8 templates with fields', () async {
    final db = testDb();
    addTearDown(db.close);
    await seedDefaultTemplates(db);
    final templates = await db.select(db.measurementTemplates).get();
    expect(templates.length, 8);
    final fields = await db.select(db.templateFields).get();
    expect(fields.length, greaterThan(30));
    // idempotent
    await seedDefaultTemplates(db);
    expect((await db.select(db.measurementTemplates).get()).length, 8);
  });
}
