import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'app_database.dart';

const _uuid = Uuid();

Future<void> seedDefaultTemplates(AppDatabase db) async {
  final existing = await db.select(db.measurementTemplates).get();
  if (existing.isNotEmpty) return;

  final templates = <String, List<(String, String, String?, List<String>?)>>{
    // name: [(label, type, unit, options)]
    'Shalwar Kameez': [
      ('Length', 'number', 'in', null), ('Shoulder', 'number', 'in', null),
      ('Sleeve', 'number', 'in', null), ('Chest', 'number', 'in', null),
      ('Waist', 'number', 'in', null), ('Neck', 'number', 'in', null),
      ('Damaan', 'number', 'in', null), ('Shalwar Length', 'number', 'in', null),
      ('Bottom (Paincha)', 'number', 'in', null),
      ('Collar Style', 'dropdown', null, ['Ban', 'Collar', 'Round']),
      ('Pocket Style', 'dropdown', null, ['Side', 'Front', 'Hidden', 'None']),
      ('Front Buttons', 'dropdown', null, ['Visible', 'Hidden']),
    ],
    'Pant': [
      ('Length', 'number', 'in', null), ('Waist', 'number', 'in', null),
      ('Hip', 'number', 'in', null), ('Thigh', 'number', 'in', null),
      ('Knee', 'number', 'in', null), ('Bottom', 'number', 'in', null),
      ('Pocket Style', 'dropdown', null, ['Slant', 'Straight', 'None']),
      ('Pleats', 'checkbox', null, null),
    ],
    'Coat': [
      ('Length', 'number', 'in', null), ('Shoulder', 'number', 'in', null),
      ('Sleeve', 'number', 'in', null), ('Chest', 'number', 'in', null),
      ('Waist', 'number', 'in', null), ('Cross Back', 'number', 'in', null),
      ('Buttons', 'dropdown', null, ['1 Button', '2 Buttons', '3 Buttons', 'Double Breasted']),
    ],
    'Waistcoat': [
      ('Length', 'number', 'in', null), ('Chest', 'number', 'in', null),
      ('Waist', 'number', 'in', null), ('Shoulder', 'number', 'in', null),
      ('Buttons', 'number', null, null),
    ],
    'Sherwani': [
      ('Length', 'number', 'in', null), ('Shoulder', 'number', 'in', null),
      ('Sleeve', 'number', 'in', null), ('Chest', 'number', 'in', null),
      ('Waist', 'number', 'in', null), ('Hip', 'number', 'in', null),
      ('Collar', 'number', 'in', null),
    ],
    'School Uniform': [
      ('Shirt Length', 'number', 'in', null), ('Shoulder', 'number', 'in', null),
      ('Sleeve', 'number', 'in', null), ('Chest', 'number', 'in', null),
      ('Pant Length', 'number', 'in', null), ('Pant Waist', 'number', 'in', null),
    ],
    'Ladies Suit': [
      ('Kameez Length', 'number', 'in', null), ('Shoulder', 'number', 'in', null),
      ('Sleeve', 'number', 'in', null), ('Chest', 'number', 'in', null),
      ('Waist', 'number', 'in', null), ('Hip', 'number', 'in', null),
      ('Damaan', 'number', 'in', null), ('Trouser Length', 'number', 'in', null),
      ('Bottom', 'number', 'in', null),
      ('Neck Style', 'dropdown', null, ['Round', 'V-Neck', 'Boat', 'Collar']),
    ],
    'Abaya': [
      ('Length', 'number', 'in', null), ('Shoulder', 'number', 'in', null),
      ('Sleeve', 'number', 'in', null), ('Chest', 'number', 'in', null),
      ('Hip', 'number', 'in', null), ('Bottom Width', 'number', 'in', null),
      ('Closed Front', 'checkbox', null, null),
    ],
  };
  const icons = {
    'Shalwar Kameez': 'shirt', 'Pant': 'ruler', 'Coat': 'briefcase',
    'Waistcoat': 'layers', 'Sherwani': 'crown', 'School Uniform': 'graduationCap',
    'Ladies Suit': 'flower2', 'Abaya': 'moon',
  };

  await db.transaction(() async {
    var t = 0;
    for (final entry in templates.entries) {
      final templateId = _uuid.v4();
      await db.into(db.measurementTemplates).insert(MeasurementTemplatesCompanion.insert(
            id: templateId,
            name: entry.key,
            icon: Value(icons[entry.key] ?? 'shirt'),
            sortOrder: Value(t++),
          ));
      var f = 0;
      for (final (label, type, unit, options) in entry.value) {
        await db.into(db.templateFields).insert(TemplateFieldsCompanion.insert(
              id: _uuid.v4(),
              templateId: templateId,
              label: label,
              fieldType: type,
              unit: Value(unit),
              options: Value(options == null ? null : jsonEncode(options)),
              sortOrder: Value(f++),
            ));
      }
    }
  });
}
