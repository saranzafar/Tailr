import 'package:flutter_test/flutter_test.dart';
import 'package:tailr/core/formatting.dart';

void main() {
  test('money formatting', () {
    expect(formatMoney(1500), 'Rs. 1,500');
    expect(formatMoney(0), 'Rs. 0');
    expect(formatMoney(1500.5), 'Rs. 1,500.50');
  });
}
