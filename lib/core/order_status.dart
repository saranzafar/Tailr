import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum OrderStatus {
  received(Color(0xFF8A7568)),
  cutting(Color(0xFFB26A00)),
  stitching(Color(0xFF4E5BA6)),
  trial(Color(0xFF8E5BA6)),
  ironing(Color(0xFF00838F)),
  ready(Color(0xFF2E7D32)),
  delivered(Color(0xFF455A64)),
  cancelled(Color(0xFFC62828));

  const OrderStatus(this.color);
  final Color color;

  String get dbValue => name;
  static OrderStatus fromDb(String v) => OrderStatus.values.byName(v);

  OrderStatus? get next => switch (this) {
        received => cutting,
        cutting => stitching,
        stitching => trial,
        trial => ironing,
        ironing => ready,
        ready => delivered,
        delivered || cancelled => null,
      };

  IconData get icon => switch (this) {
        received => LucideIcons.inbox,
        cutting => LucideIcons.scissors,
        stitching => LucideIcons.pencilRuler,
        trial => LucideIcons.shirt,
        ironing => LucideIcons.flame,
        ready => LucideIcons.circleCheck,
        delivered => LucideIcons.packageCheck,
        cancelled => LucideIcons.circleX,
      };
}
