import 'package:flutter/material.dart';

import '../../../app/theme.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.count,
    required this.label,
    required this.color,
    this.icon,
    this.wide = false,
  });

  final int count;
  final String label;
  final Color color;
  final IconData? icon;

  /// When true, lays out as a single compact row (icon + count + label)
  /// instead of a stacked column — used for the full-width customers card.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final countText = Text(
      '$count',
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
    final labelText = Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        color: AppColors.textSecondary,
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: wide
            ? Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: color),
                    const SizedBox(width: 12),
                  ],
                  countText,
                  const SizedBox(width: 8),
                  labelText,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: color),
                    const SizedBox(height: 8),
                  ],
                  countText,
                  const SizedBox(height: 4),
                  labelText,
                ],
              ),
      ),
    );
  }
}
