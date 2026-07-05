import 'package:flutter/material.dart';
import 'package:tailr/l10n/gen/app_localizations.dart';
import '../order_status.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final OrderStatus status;

  static String label(BuildContext context, OrderStatus s) {
    final l10n = AppLocalizations.of(context);
    return switch (s) {
      OrderStatus.received => l10n.statusReceived,
      OrderStatus.cutting => l10n.statusCutting,
      OrderStatus.stitching => l10n.statusStitching,
      OrderStatus.trial => l10n.statusTrial,
      OrderStatus.ironing => l10n.statusIroning,
      OrderStatus.ready => l10n.statusReady,
      OrderStatus.delivered => l10n.statusDelivered,
      OrderStatus.cancelled => l10n.statusCancelled,
    };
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
