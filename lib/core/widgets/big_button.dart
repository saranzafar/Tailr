import 'package:flutter/material.dart';
import '../../app/theme.dart';

class BigButton extends StatelessWidget {
  const BigButton({super.key, required this.label, required this.icon,
      required this.onPressed, this.destructive = false});
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: destructive
          ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
          : null,
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      label: Text(label),
    );
  }
}
