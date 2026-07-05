import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../db/app_database.dart';

const _uuid = Uuid();

class CustomerRepository {
  CustomerRepository(this.db);
  final AppDatabase db;

  SimpleSelectStatement<$CustomersTable, Customer> _alive() =>
      db.select(db.customers)..where((c) => c.deletedAt.isNull());

  Stream<List<Customer>> watchAll({String query = ''}) {
    final q = _alive()..orderBy([(c) => OrderingTerm.asc(c.name)]);
    if (query.trim().isNotEmpty) {
      final like = '%${query.trim()}%';
      q.where((c) => c.name.like(like) | c.phone.like(like));
    }
    return q.watch();
  }

  Stream<Customer?> watchById(String id) =>
      (db.select(db.customers)..where((c) => c.id.equals(id))).watchSingleOrNull();

  Stream<int> watchCount() {
    final count = db.customers.id.count();
    final q = db.selectOnly(db.customers)
      ..addColumns([count])
      ..where(db.customers.deletedAt.isNull());
    return q.map((r) => r.read(count)!).watchSingle();
  }

  Future<String> create({required String name, required String phone,
      String? whatsapp, String? email, String? address, String? notes}) async {
    final id = _uuid.v4();
    await db.into(db.customers).insert(CustomersCompanion.insert(
          id: id, name: name, phone: phone,
          whatsapp: Value(whatsapp), email: Value(email),
          address: Value(address), notes: Value(notes),
        ));
    return id;
  }

  Future<void> update(String id, {required String name, required String phone,
      required String? whatsapp, required String? email,
      required String? address, required String? notes}) =>
      (db.update(db.customers)..where((c) => c.id.equals(id))).write(
        CustomersCompanion(
          name: Value(name), phone: Value(phone), whatsapp: Value(whatsapp),
          email: Value(email), address: Value(address), notes: Value(notes),
          updatedAt: Value(DateTime.now()), syncStatus: const Value('local'),
        ),
      );

  Future<void> softDelete(String id) =>
      (db.update(db.customers)..where((c) => c.id.equals(id))).write(
        CustomersCompanion(
          deletedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value('local'),
        ),
      );

  Stream<List<CustomerPreference>> watchPreferences(String customerId) =>
      (db.select(db.customerPreferences)
            ..where((p) => p.customerId.equals(customerId) & p.deletedAt.isNull())
            ..orderBy([(p) => OrderingTerm.asc(p.createdAt)]))
          .watch();

  Future<void> addPreference(String customerId, String content) =>
      db.into(db.customerPreferences).insert(CustomerPreferencesCompanion.insert(
            id: _uuid.v4(), customerId: customerId, content: content,
          ));

  Future<void> deletePreference(String id) =>
      (db.update(db.customerPreferences)..where((p) => p.id.equals(id))).write(
        CustomerPreferencesCompanion(
          deletedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value('local'),
        ),
      );
}
