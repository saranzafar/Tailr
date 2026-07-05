import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tailr/core/order_status.dart';
import 'package:tailr/data/db/app_database.dart';
import 'package:tailr/data/repositories/customer_repository.dart';
import 'package:tailr/data/repositories/order_repository.dart';

void main() {
  late AppDatabase db;
  late OrderRepository repo;
  late String customerId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = OrderRepository(db);
    customerId = await CustomerRepository(db).create(name: 'Ahmed', phone: '0300');
  });
  tearDown(() => db.close());

  test('create order: number sequence, initial event', () async {
    final id1 = await repo.createOrder(customerId: customerId,
        garmentType: 'Shalwar Kameez',
        deliveryDate: DateTime.now().add(const Duration(days: 3)));
    final id2 = await repo.createOrder(customerId: customerId,
        garmentType: 'Pant', deliveryDate: DateTime.now());
    final o1 = (await repo.watchById(id1).first)!;
    final o2 = (await repo.watchById(id2).first)!;
    expect(o1.orderNumber, 'TLR-0001');
    expect(o2.orderNumber, 'TLR-0002');
    expect(o1.status, 'received');
    final events = await repo.watchEvents(id1).first;
    expect(events.single.eventType, 'received');
  });

  test('status update appends event', () async {
    final id = await repo.createOrder(customerId: customerId,
        garmentType: 'Coat', deliveryDate: DateTime.now());
    await repo.updateStatus(id, OrderStatus.cutting);
    await repo.updateStatus(id, OrderStatus.stitching, note: 'fabric ok');
    expect((await repo.watchById(id).first)!.status, 'stitching');
    final events = await repo.watchEvents(id).first;
    expect(events.map((e) => e.eventType), ['received', 'cutting', 'stitching']);
    expect(events.last.note, 'fabric ok');
  });

  test('stats', () async {
    final now = DateTime.now();
    await repo.createOrder(customerId: customerId, garmentType: 'A',
        deliveryDate: now.add(const Duration(days: 5)));
    final dueTodayId = await repo.createOrder(customerId: customerId,
        garmentType: 'B', deliveryDate: now);
    final overdueId = await repo.createOrder(customerId: customerId,
        garmentType: 'C', deliveryDate: now.subtract(const Duration(days: 2)));
    final deliveredId = await repo.createOrder(customerId: customerId,
        garmentType: 'D', deliveryDate: now);
    await repo.updateStatus(deliveredId, OrderStatus.delivered);
    await repo.updateStatus(dueTodayId, OrderStatus.ready);

    final stats = await repo.watchStats().first;
    expect(stats.customers, 1);
    expect(stats.active, 3);
    expect(stats.ready, 1);
    expect(stats.dueToday, 1);
    expect(stats.overdue, 1);
    expect(overdueId, isNotNull);
  });

  test('search by number, name, garment', () async {
    await repo.createOrder(customerId: customerId, garmentType: 'Sherwani',
        deliveryDate: DateTime.now());
    expect((await repo.search('TLR-0001')).length, 1);
    expect((await repo.search('sherw')).length, 1);
    expect((await repo.search('ahmed')).length, 1);
    expect((await repo.search('zzz')), isEmpty);
  });
}
