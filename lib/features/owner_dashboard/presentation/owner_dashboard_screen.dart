import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/kpi_card.dart';
import '../../faults/domain/fault_event.dart';
import '../../faults/presentation/fault_providers.dart';
import '../../tickets/domain/support_ticket.dart';
import '../../tickets/presentation/ticket_detail_drawer.dart';
import '../../tickets/presentation/ticket_providers.dart';
import '../../vehicles/domain/dealer.dart';
import '../../vehicles/presentation/vehicle_providers.dart';
import 'widgets/dealer_tickets_bar_chart.dart';
import 'widgets/escalation_table.dart';
import 'widgets/fault_distribution_pie_chart.dart';

class OwnerDashboardScreen extends ConsumerStatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  ConsumerState<OwnerDashboardScreen> createState() =>
      _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends ConsumerState<OwnerDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final orgAsync = ref.watch(organizationProvider);
    final dealersAsync = ref.watch(dealersStreamProvider);
    final faultsAsync = ref.watch(faultsStreamProvider);
    final ticketsAsync = ref.watch(ticketsStreamProvider);
    final dealerLookup = ref.watch(dealerLookupProvider);

    final orgName = orgAsync.valueOrNull?.name ?? 'CarSync Motors Global';

    return AppShell(
      title: 'Company Owner Command Center',
      subtitle: '$orgName • Multi-Dealer Telemetry & SLA Overview',
      selectedIndex: _selectedIndex,
      onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
      onAlertAction: (alert) {
        if (alert.ticketId != null) {
          showTicketDetailDrawer(context, ticketId: alert.ticketId!);
        }
      },
      destinations: const [
        ShellNavDestination(
          label: 'Overview',
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
        ),
        ShellNavDestination(
          label: 'Escalations',
          icon: Icons.warning_amber_outlined,
          selectedIcon: Icons.warning_amber_rounded,
        ),
        ShellNavDestination(
          label: 'Dealers',
          icon: Icons.storefront_outlined,
          selectedIcon: Icons.storefront_rounded,
        ),
      ],
      body: Builder(
        builder: (context) {
          if (faultsAsync.isLoading ||
              ticketsAsync.isLoading ||
              dealersAsync.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (faultsAsync.hasError || ticketsAsync.hasError) {
            return EmptyState(
              icon: Icons.error_outline,
              title: 'Unable to load analytics',
              subtitle:
                  '${faultsAsync.error ?? ticketsAsync.error ?? 'Unknown error'}',
            );
          }

          final dealers = dealersAsync.valueOrNull ?? const <Dealer>[];
          final faults = faultsAsync.valueOrNull ?? const <FaultEvent>[];
          final tickets = ticketsAsync.valueOrNull ?? const <SupportTicket>[];

          final activeCriticalFaults = faults
              .where((f) => f.isCritical && f.status != FaultStatus.resolved)
              .length;
          final openTickets = tickets
              .where((t) => t.status != TicketStatus.resolved)
              .length;
          final escalatedIssues =
              tickets.where((t) => t.escalationFlag).length;
          final avgSla = dealers.isEmpty
              ? 0.0
              : dealers
                      .map((d) => d.slaCompliancePercent)
                      .reduce((a, b) => a + b) /
                  dealers.length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1380),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        final columns = w >= 1020 ? 4 : (w >= 540 ? 2 : 1);
                        final cardWidth = (w - (columns - 1) * 14) / columns;

                        return Wrap(
                          spacing: 14,
                          runSpacing: 14,
                          children: [
                            SizedBox(
                              width: cardWidth,
                              child: KpiCard(
                                title: 'Active Critical Faults',
                                value: '$activeCriticalFaults',
                                subtitle: 'Unresolved P/B/U critical DTCs',
                                icon: Icons.crisis_alert_rounded,
                                accentColor: AppTheme.criticalColor,
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: KpiCard(
                                title: 'Open Tickets',
                                value: '$openTickets',
                                subtitle: 'Across ${dealers.length} dealerships',
                                icon: Icons.confirmation_number_outlined,
                                accentColor:
                                    Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: KpiCard(
                                title: 'Dealer SLA Compliance',
                                value: '${avgSla.toStringAsFixed(1)}%',
                                subtitle: 'Target benchmark: 95.0%',
                                icon: Icons.verified_outlined,
                                accentColor: avgSla >= 92
                                    ? AppTheme.successColor
                                    : AppTheme.warningColor,
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: KpiCard(
                                title: 'Escalated Issues',
                                value: '$escalatedIssues',
                                subtitle: 'Flagged for owner review',
                                icon: Icons.trending_up_rounded,
                                accentColor: AppTheme.warningColor,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 22),
                    if (_selectedIndex == 0) ...[
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 900;
                          final pieChart =
                              FaultDistributionPieChart(faults: faults);
                          final barChart = DealerTicketsBarChart(
                            dealers: dealers,
                            tickets: tickets,
                          );

                          if (wide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: pieChart),
                                const SizedBox(width: 16),
                                Expanded(child: barChart),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              pieChart,
                              const SizedBox(height: 16),
                              barChart,
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      EscalationTable(
                        tickets: tickets,
                        faults: faults,
                        dealerLookup: dealerLookup,
                      ),
                    ] else if (_selectedIndex == 1) ...[
                      EscalationTable(
                        tickets: tickets,
                        faults: faults,
                        dealerLookup: dealerLookup,
                      ),
                    ] else ...[
                      _DealerDirectoryGrid(dealers: dealers, tickets: tickets),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DealerDirectoryGrid extends StatelessWidget {
  const _DealerDirectoryGrid({
    required this.dealers,
    required this.tickets,
  });

  final List<Dealer> dealers;
  final List<SupportTicket> tickets;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 900 ? 2 : 1;
        final itemWidth = (w - (cols - 1) * 14) / cols;

        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: dealers.map((dealer) {
            final dealerTickets =
                tickets.where((t) => t.dealerId == dealer.dealerId).toList();
            final open = dealerTickets
                .where((t) => t.status != TicketStatus.resolved)
                .length;
            final escalated =
                dealerTickets.where((t) => t.escalationFlag).length;
            final slaColor = dealer.slaCompliancePercent >= 93
                ? AppTheme.successColor
                : (dealer.slaCompliancePercent >= 89
                    ? AppTheme.warningColor
                    : AppTheme.criticalColor);

            return SizedBox(
              width: itemWidth,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: colorScheme.primary.withAlpha(28),
                            foregroundColor: colorScheme.primary,
                            child: const Icon(Icons.storefront_outlined),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dealer.name,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${dealer.city} • ${dealer.serviceBayCount} service bays',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${dealer.slaCompliancePercent.toStringAsFixed(1)}%',
                            style: textTheme.titleMedium?.copyWith(
                              color: slaColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: (dealer.slaCompliancePercent / 100)
                            .clamp(0.0, 1.0),
                        color: slaColor,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                        minHeight: 6,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Open Tickets: $open',
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Escalated: $escalated',
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: escalated > 0
                                  ? AppTheme.criticalColor
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            dealer.phone,
                            style: textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
