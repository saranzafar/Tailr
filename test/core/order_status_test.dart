import 'package:flutter_test/flutter_test.dart';
import 'package:tailr/core/order_status.dart';

void main() {
  test('status progression chain', () {
    expect(OrderStatus.received.next, OrderStatus.cutting);
    expect(OrderStatus.ready.next, OrderStatus.delivered);
    expect(OrderStatus.delivered.next, isNull);
    expect(OrderStatus.cancelled.next, isNull);
  });
  test('db round trip', () {
    for (final s in OrderStatus.values) {
      expect(OrderStatus.fromDb(s.dbValue), s);
    }
  });
}
