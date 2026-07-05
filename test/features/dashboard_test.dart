import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tailr/data/db/app_database.dart';
import 'package:tailr/data/providers.dart';
import 'package:tailr/data/repositories/customer_repository.dart';
import 'package:tailr/data/repositories/order_repository.dart';
import 'package:tailr/features/dashboard/dashboard_screen.dart';
import 'package:tailr/l10n/gen/app_localizations.dart';

void main() {
  testWidgets('dashboard shows stats and due orders', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final cid = await CustomerRepository(db).create(name: 'Ahmed', phone: '0300');
    await OrderRepository(db).createOrder(
        customerId: cid, garmentType: 'Kameez', deliveryDate: DateTime.now());

    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DashboardScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('TLR-0001'), findsOneWidget);
    expect(find.text('Ahmed'), findsWidgets);
  });
}
