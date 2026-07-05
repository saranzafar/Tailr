import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n_ext.dart';

class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.currentIndex});

  final int currentIndex;

  static const _routes = ['/', '/customers', '/orders', '/settings'];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) => context.go(_routes[index]),
      destinations: [
        NavigationDestination(icon: const Icon(LucideIcons.house), label: l10n.appName),
        NavigationDestination(icon: const Icon(LucideIcons.users), label: l10n.customers),
        NavigationDestination(icon: const Icon(LucideIcons.package), label: l10n.orders),
        NavigationDestination(icon: const Icon(LucideIcons.settings), label: l10n.settings),
      ],
    );
  }
}
