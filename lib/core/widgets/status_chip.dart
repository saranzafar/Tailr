import 'package:flutter/material.dart';
import '../order_status.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final OrderStatus status;

  static String label(BuildContext context, OrderStatus s) {
    // Temporary label using s.name - will be replaced with l10n in Task 3
    return s.name[0].toUpperCase() + s.name.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(status.icon, size: 16, color: status.color),
        const SizedBox(width: 6),
        Text(label(context, status),
            style: TextStyle(color: status.color, fontWeight: FontWeight.w600, fontSize: 13)),
      ]),
    );
  }
}
