import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme.dart';
import '../../core/l10n_ext.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../data/providers.dart';
import '../orders/widgets/order_card.dart';
import 'widgets/quick_action_button.dart';
import 'widgets/stat_card.dart';

final dashboardStatsProvider =
    StreamProvider.autoDispose((ref) => ref.watch(orderRepoProvider).watchStats());
final activeOrdersProvider =
    StreamProvider.autoDispose((ref) => ref.watch(orderRepoProvider).watchActive());

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stats = ref.watch(dashboardStatsProvider).value;
    final activeOrders = ref.watch(activeOrdersProvider).value ?? const [];
    final dueSoon = activeOrders.take(5).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.appName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.push('/settings'),
                      icon: const Icon(LucideIcons.settings),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(
                child: StatCard(
                  count: stats?.customers ?? 0,
                  label: l10n.totalCustomers,
                  color: AppColors.primary,
                  icon: LucideIcons.users,
                  wide: true,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        count: stats?.active ?? 0,
                        label: l10n.activeOrders,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        count: stats?.ready ?? 0,
                        label: l10n.readyOrders,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        count: stats?.dueToday ?? 0,
                        label: l10n.dueToday,
                        color: AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        count: stats?.overdue ?? 0,
                        label: l10n.overdue,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Text(
                  l10n.quickActions.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: QuickActionButton(
                            icon: LucideIcons.userPlus,
                            label: l10n.addCustomer,
                            onTap: () => context.push('/customers/add'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: QuickActionButton(
                            icon: LucideIcons.plus,
                            label: l10n.newOrder,
                            onTap: () => context.push('/orders/new'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: QuickActionButton(
                            icon: LucideIcons.search,
                            label: l10n.search,
                            onTap: () => context.push('/search'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: QuickActionButton(
                            icon: LucideIcons.ruler,
                            label: l10n.measurements,
                            onTap: () => context.push('/templates'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Text(
                  l10n.dueSoon.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
            if (dueSoon.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      l10n.nothingDueSoon,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverList.separated(
                  itemCount: dueSoon.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = dueSoon[index];
                    return OrderCard(
                      item: item,
                      onTap: () => context.push('/orders/${item.order.id}'),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: const AppNavBar(currentIndex: 0),
    );
  }
}
