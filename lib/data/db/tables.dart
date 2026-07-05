import 'package:drift/drift.dart';

mixin SyncColumns on Table {
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('local'))();
}

@DataClassName('Customer')
class Customers extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get phone => text()();
  TextColumn get whatsapp => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get notes => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MeasurementTemplate')
class MeasurementTemplates extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get icon => text().withDefault(const Constant('shirt'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TemplateField')
class TemplateFields extends Table with SyncColumns {
  TextColumn get templateId => text().references(MeasurementTemplates, #id)();
  TextColumn get label => text()();
  TextColumn get fieldType => text()(); // number|text|dropdown|checkbox|date
  TextColumn get options => text().nullable()(); // JSON array for dropdown
  TextColumn get unit => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Measurement')
class Measurements extends Table with SyncColumns {
  TextColumn get customerId => text().references(Customers, #id)();
  TextColumn get templateId => text().references(MeasurementTemplates, #id)();
  TextColumn get label => text().withDefault(const Constant(''))();
  DateTimeColumn get takenAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get notes => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MeasurementValue')
class MeasurementValues extends Table with SyncColumns {
  TextColumn get measurementId => text().references(Measurements, #id)();
  TextColumn get fieldId => text().references(TemplateFields, #id)();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Order')
class Orders extends Table with SyncColumns {
  TextColumn get orderNumber => text().unique()();
  TextColumn get customerId => text().references(Customers, #id)();
  TextColumn get garmentType => text()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  TextColumn get measurementId => text().nullable()();
  DateTimeColumn get deliveryDate => dateTime()();
  BoolColumn get isUrgent => boolean().withDefault(const Constant(false))();
  RealColumn get advanceAmount => real().withDefault(const Constant(0))();
  RealColumn get totalAmount => real().withDefault(const Constant(0))();
  TextColumn get specialInstructions => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('received'))();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('OrderEvent')
class OrderEvents extends Table with SyncColumns {
  TextColumn get orderId => text().references(Orders, #id)();
  TextColumn get eventType => text()(); // an OrderStatus dbValue, or 'note'
  TextColumn get note => text().nullable()();
  DateTimeColumn get occurredAt => dateTime().withDefault(currentDateAndTime)();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CustomerPreference')
class CustomerPreferences extends Table with SyncColumns {
  TextColumn get customerId => text().references(Customers, #id)();
  TextColumn get content => text()();
  @override
  Set<Column> get primaryKey => {id};
}
