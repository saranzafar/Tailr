import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/theme.dart';
import '../../../core/formatting.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/order_status.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/repositories/order_repository.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.item, required this.onTap});

  final OrderWithCustomer item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final order = item.order;
    final status = OrderStatus.fromDb(order.status);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final deliveryDay =
        DateTime(order.deliveryDate.year, order.deliveryDate.month, order.deliveryDate.day);

    final bool isOverdue = deliveryDay.isBefore(today);
    final bool isToday = deliveryDay == today;
    final bool isTomorrow = deliveryDay == tomorrow;

    final Color dateColor = isOverdue
        ? AppColors.danger
        : isToday
            ? AppColors.warning
            : AppColors.textSecondary;

    final String dateText = isToday
        ? l10n.today
        : isTomorrow
            ? l10n.tomorrow
            : formatDate(order.deliveryDate, Localizations.localeOf(context).toString());

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      order.orderNumber,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  if (order.isUrgent) ...[
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(LucideIcons.zap, size: 14, color: AppColors.warning),
                    ),
                    const SizedBox(width: 8),
                  ],
                  StatusChip(status: status),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    item.customer.name,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.text),
                  ),
                  const Text(' · ', style: TextStyle(color: AppColors.textSecondary)),
                  Expanded(
                    child: Text(
                      order.garmentType,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                dateText,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: dateColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
