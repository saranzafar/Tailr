import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db/app_database.dart';
import 'repositories/customer_repository.dart';
import 'repositories/measurement_repository.dart';
import 'repositories/order_repository.dart';
import 'repositories/template_repository.dart';

final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('override in main'),
);

final customerRepoProvider = Provider(
  (ref) => CustomerRepository(ref.watch(databaseProvider)),
);

final templateRepoProvider = Provider(
  (ref) => TemplateRepository(ref.watch(databaseProvider)),
);

final measurementRepoProvider = Provider(
  (ref) => MeasurementRepository(ref.watch(databaseProvider)),
);

final orderRepoProvider = Provider(
  (ref) => OrderRepository(ref.watch(databaseProvider)),
);
