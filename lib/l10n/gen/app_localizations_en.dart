// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Tailr';

  @override
  String get welcomeTitle1 => 'Your notebook, made digital';

  @override
  String get welcomeBody1 =>
      'Customers, measurements and orders — all in one place, always in your pocket.';

  @override
  String get welcomeTitle2 => 'Works without internet';

  @override
  String get welcomeBody2 =>
      'Everything is saved on your phone. No account, no login, no internet needed.';

  @override
  String get welcomeTitle3 => 'Faster than paper';

  @override
  String get welcomeBody3 =>
      'Save a customer in seconds. Find any measurement instantly.';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get getStarted => 'Get Started';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get dashboard => 'Home';

  @override
  String get customers => 'Customers';

  @override
  String get orders => 'Orders';

  @override
  String get settings => 'Settings';

  @override
  String get totalCustomers => 'Customers';

  @override
  String get activeOrders => 'Active';

  @override
  String get readyOrders => 'Ready';

  @override
  String get dueToday => 'Due Today';

  @override
  String get overdue => 'Overdue';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get addCustomer => 'Add Customer';

  @override
  String get newOrder => 'New Order';

  @override
  String get search => 'Search';

  @override
  String get measurements => 'Measurements';

  @override
  String get dueSoon => 'Due Soon';

  @override
  String get nothingDueSoon => 'Nothing due soon. Enjoy the calm!';

  @override
  String get customerName => 'Full Name';

  @override
  String get phone => 'Phone Number';

  @override
  String get whatsapp => 'WhatsApp Number (optional)';

  @override
  String get email => 'Email (optional)';

  @override
  String get address => 'Address (optional)';

  @override
  String get notes => 'Notes';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get requiredField => 'This field is required';

  @override
  String get customerSaved => 'Customer saved';

  @override
  String get noCustomersYet => 'No customers yet';

  @override
  String get addFirstCustomer =>
      'Add your first customer — it takes 30 seconds.';

  @override
  String get searchCustomersHint => 'Search name or phone…';

  @override
  String get call => 'Call';

  @override
  String get preferences => 'Preferences';

  @override
  String get addPreference => 'Add preference';

  @override
  String get preferenceHint => 'e.g. Prefers loose fitting';

  @override
  String get orderHistory => 'Orders';

  @override
  String get noOrdersYet => 'No orders yet';

  @override
  String get noMeasurementsYet => 'No measurements yet';

  @override
  String get takeMeasurements => 'Take Measurements';

  @override
  String get measurementTemplates => 'Measurement Templates';

  @override
  String get newTemplate => 'New Template';

  @override
  String get templateName => 'Template name';

  @override
  String get addField => 'Add Field';

  @override
  String get fieldLabel => 'Field name';

  @override
  String get fieldType => 'Type';

  @override
  String get typeNumber => 'Number';

  @override
  String get typeText => 'Text';

  @override
  String get typeDropdown => 'Dropdown';

  @override
  String get typeCheckbox => 'Checkbox';

  @override
  String get typeDate => 'Date';

  @override
  String get dropdownOptions => 'Options (comma separated)';

  @override
  String get unit => 'Unit (e.g. in)';

  @override
  String get archiveTemplate => 'Archive template';

  @override
  String get chooseTemplate => 'Choose a template';

  @override
  String get measurementLabel => 'Label (e.g. Eid suit)';

  @override
  String get measurementSaved => 'Measurement saved';

  @override
  String get orderNumber => 'Order Number';

  @override
  String get garmentType => 'Garment';

  @override
  String get quantity => 'Quantity';

  @override
  String get deliveryDate => 'Delivery Date';

  @override
  String get urgentOrder => 'Urgent order';

  @override
  String get advancePayment => 'Advance (Rs.)';

  @override
  String get totalAmount => 'Total (Rs.)';

  @override
  String get remaining => 'Remaining';

  @override
  String get specialInstructions => 'Special instructions';

  @override
  String get selectCustomer => 'Select customer';

  @override
  String get selectMeasurement => 'Measurement (optional)';

  @override
  String get createOrder => 'Create Order';

  @override
  String get orderCreated => 'Order created';

  @override
  String get orderDetails => 'Order Details';

  @override
  String get timeline => 'Timeline';

  @override
  String get payment => 'Payment';

  @override
  String get advance => 'Advance';

  @override
  String get total => 'Total';

  @override
  String markAs(String status) {
    return 'Mark as $status';
  }

  @override
  String confirmStatusChange(String status) {
    return 'Move this order to $status?';
  }

  @override
  String get cancelOrder => 'Cancel Order';

  @override
  String get confirmCancelOrder => 'Cancel this order? This cannot be undone.';

  @override
  String get statusReceived => 'Received';

  @override
  String get statusCutting => 'Cutting';

  @override
  String get statusStitching => 'Stitching';

  @override
  String get statusTrial => 'Trial';

  @override
  String get statusIroning => 'Ironing';

  @override
  String get statusReady => 'Ready';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get searchHint => 'Name, phone, order number…';

  @override
  String get searchEmpty => 'Type to search customers and orders';

  @override
  String get noResults => 'No results found';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get urdu => 'اردو';

  @override
  String get backup => 'Backup';

  @override
  String get backupComingSoon =>
      'Automatic cloud backup is coming in the next update. Your data is safe on this phone.';

  @override
  String get about => 'About';

  @override
  String get aboutBody => 'Built for Tailors. Designed for Simplicity.';

  @override
  String get deliveryTomorrow => 'Delivery tomorrow';

  @override
  String get deliveryToday => 'Delivery today';

  @override
  String get orderOverdue => 'Order overdue';

  @override
  String notificationOrderBody(String orderNumber, String customerName) {
    return 'Order $orderNumber for $customerName';
  }

  @override
  String get confirmDelete => 'Delete this? You can\'t undo this action.';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String daysLate(int days) {
    return '$days days late';
  }

  @override
  String items(int count) {
    return '$count items';
  }
}
