import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tailr/data/db/app_database.dart';
import 'package:tailr/data/repositories/customer_repository.dart';

void main() {
  late AppDatabase db;
  late CustomerRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = CustomerRepository(db);
  });
  tearDown(() => db.close());

  test('create, watch, search, soft delete', () async {
    final id = await repo.create(name: 'Ahmed Khan', phone: '03001234567');
    await repo.create(name: 'Bilal Shah', phone: '03217654321');

    expect((await repo.watchAll().first).length, 2);
    expect((await repo.watchAll(query: 'ahmed').first).map((c) => c.id), [id]);
    expect((await repo.watchAll(query: '0321').first).length, 1);
    expect(await repo.watchCount().first, 2);

    await repo.softDelete(id);
    expect((await repo.watchAll().first).length, 1);
    expect(await repo.watchCount().first, 1);
  });

  test('update bumps updatedAt and resets syncStatus', () async {
    final id = await repo.create(name: 'A', phone: '1', email: 'a@example.com');
    final before = (await repo.watchById(id).first)!;
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    await repo.update(id,
        name: 'B',
        phone: '1',
        whatsapp: before.whatsapp,
        email: before.email,
        address: before.address,
        notes: before.notes);
    final after = (await repo.watchById(id).first)!;
    expect(after.name, 'B');
    expect(after.updatedAt.isAfter(before.updatedAt), isTrue);
    expect(after.syncStatus, 'local');
    expect(after.email, 'a@example.com');
  });

  test('preferences', () async {
    final id = await repo.create(name: 'A', phone: '1');
    await repo.addPreference(id, 'Prefers loose fitting');
    final prefs = await repo.watchPreferences(id).first;
    expect(prefs.single.content, 'Prefers loose fitting');
    await repo.deletePreference(prefs.single.id);
    expect((await repo.watchPreferences(id).first), isEmpty);
  });
}
