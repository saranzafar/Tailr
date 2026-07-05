import 'dart:async';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/order_status.dart';
import '../db/app_database.dart';

const _uuid = Uuid();

class OrderWithCustomer {
  OrderWithCustomer({required this.order, required this.customer});
  final Order order;
  final Customer customer;
}

class DashboardStats {
  const DashboardStats({
    required this.customers,
    required this.active,
    required this.ready,
    required this.dueToday,
    required this.overdue,
  });

  final int customers;
  final int active;
  final int ready;
  final int dueToday;
  final int overdue;
}

class OrderRepository {
  OrderRepository(this.db);
  final AppDatabase db;

  Future<String> createOrder({
    required String customerId,
    required String garmentType,
    required DateTime deliveryDate,
    int quantity = 1,
    String? measurementId,
    bool isUrgent = false,
    double advanceAmount = 0,
    double totalAmount = 0,
    String? specialInstructions,
  }) async {
    final id = _uuid.v4();
    await db.transaction(() async {
      final countExp = db.orders.id.count();
      final row = await (db.selectOnly(db.orders)..addColumns([countExp])).getSingle();
      var seq = (row.read(countExp) ?? 0) + 1;
      while (true) {
        final number = 'TLR-${seq.toString().padLeft(4, '0')}';
        final clash = await (db.select(db.orders)
              ..where((o) => o.orderNumber.equals(number)))
            .getSingleOrNull();
        if (clash == null) {
          await db.into(db.orders).insert(OrdersCompanion.insert(
                id: id,
                orderNumber: number,
                customerId: customerId,
                garmentType: garmentType,
                deliveryDate: deliveryDate,
                quantity: Value(quantity),
                measurementId: Value(measurementId),
                isUrgent: Value(isUrgent),
                advanceAmount: Value(advanceAmount),
                totalAmount: Value(totalAmount),
                specialInstructions: Value(specialInstructions),
              ));
          break;
        }
        seq++;
      }
      await db.into(db.orderEvents).insert(OrderEventsCompanion.insert(
            id: _uuid.v4(),
            orderId: id,
            eventType: 'received',
          ));
    });
    return id;
  }

  Stream<List<OrderWithCustomer>> watchActive() {
    final q = db.select(db.orders).join([
      innerJoin(db.customers, db.customers.id.equalsExp(db.orders.customerId)),
    ])
      ..where(db.orders.deletedAt.isNull() &
          db.orders.status.isNotIn(['delivered', 'cancelled']))
      ..orderBy([
        OrderingTerm.asc(db.orders.deliveryDate),
        OrderingTerm.desc(db.orders.isUrgent),
      ]);
    return q.watch().map((rows) => rows
        .map((r) => OrderWithCustomer(
            order: r.readTable(db.orders), customer: r.readTable(db.customers)))
        .toList());
  }

  Stream<List<OrderWithCustomer>> watchAll() {
    final q = db.select(db.orders).join([
      innerJoin(db.customers, db.customers.id.equalsExp(db.orders.customerId)),
    ])
      ..where(db.orders.deletedAt.isNull())
      ..orderBy([OrderingTerm.desc(db.orders.createdAt)]);
    return q.watch().map((rows) => rows
        .map((r) => OrderWithCustomer(
            order: r.readTable(db.orders), customer: r.readTable(db.customers)))
        .toList());
  }

  Stream<List<Order>> watchByCustomer(String customerId) => (db.select(db.orders)
        ..where((o) => o.customerId.equals(customerId) & o.deletedAt.isNull())
        ..orderBy([(o) => OrderingTerm.desc(o.createdAt)]))
      .watch();

  Stream<Order?> watchById(String id) =>
      (db.select(db.orders)..where((o) => o.id.equals(id))).watchSingleOrNull();

  Stream<List<OrderEvent>> watchEvents(String orderId) => (db.select(db.orderEvents)
        ..where((e) => e.orderId.equals(orderId) & e.deletedAt.isNull())
        ..orderBy([(e) => OrderingTerm.asc(e.occurredAt)]))
      .watch();

  Future<void> updateStatus(String orderId, OrderStatus status, {String? note}) =>
      db.transaction(() async {
        await (db.update(db.orders)..where((o) => o.id.equals(orderId))).write(
          OrdersCompanion(
              status: Value(status.dbValue),
              updatedAt: Value(DateTime.now()),
              syncStatus: const Value('local')),
        );
        await db.into(db.orderEvents).insert(OrderEventsCompanion.insert(
              id: _uuid.v4(),
              orderId: orderId,
              eventType: status.dbValue,
              note: Value(note),
            ));
      });

  Stream<DashboardStats> watchStats() {
    final ordersStream =
        (db.select(db.orders)..where((o) => o.deletedAt.isNull())).watch();
    final customerCount = db.customers.id.count();
    final customersStream = (db.selectOnly(db.customers)
          ..addColumns([customerCount])
          ..where(db.customers.deletedAt.isNull()))
        .map((r) => r.read(customerCount)!)
        .watchSingle();

    late StreamController<DashboardStats> controller;
    List<Order>? latestOrders;
    int? latestCustomers;
    StreamSubscription? s1, s2;

    void emit() {
      if (latestOrders == null || latestCustomers == null) return;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));
      bool isActive(Order o) => o.status != 'delivered' && o.status != 'cancelled';
      final active = latestOrders!.where(isActive).toList();
      controller.add(DashboardStats(
        customers: latestCustomers!,
        active: active.length,
        ready: latestOrders!.where((o) => o.status == 'ready').length,
        dueToday: active
            .where((o) =>
                !o.deliveryDate.isBefore(today) && o.deliveryDate.isBefore(tomorrow))
            .length,
        overdue: active.where((o) => o.deliveryDate.isBefore(today)).length,
      ));
    }

    controller = StreamController<DashboardStats>(
      onListen: () {
        s1 = ordersStream.listen((o) {
          latestOrders = o;
          emit();
        });
        s2 = customersStream.listen((c) {
          latestCustomers = c;
          emit();
        });
      },
      onCancel: () async {
        await s1?.cancel();
        await s2?.cancel();
      },
    );
    return controller.stream;
  }

  Future<List<OrderWithCustomer>> search(String query) async {
    final like = '%${query.trim()}%';
    final q = db.select(db.orders).join([
      innerJoin(db.customers, db.customers.id.equalsExp(db.orders.customerId)),
    ])
      ..where(db.orders.deletedAt.isNull() &
          (db.orders.orderNumber.like(like) |
              db.orders.garmentType.like(like) |
              db.customers.name.like(like) |
              db.customers.phone.like(like)))
      ..limit(50);
    final rows = await q.get();
    return rows
        .map((r) => OrderWithCustomer(
            order: r.readTable(db.orders), customer: r.readTable(db.customers)))
        .toList();
  }
}
