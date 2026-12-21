import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/kpi_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../faults/domain/fault_event.dart';
import '../../faults/presentation/fault_providers.dart';
import '../../tickets/domain/support_ticket.dart';
import '../../tickets/presentation/ticket_detail_drawer.dart';
import '../../tickets/presentation/ticket_providers.dart';
import '../../vehicles/presentation/vehicle_providers.dart';
import 'widgets/dealer_queue_table.dart';

class DealerDashboardScreen extends ConsumerStatefulWidget {
  const DealerDashboardScreen({super.key});

  @override
  ConsumerState<DealerDashboardScreen> createState() =>
      _DealerDashboardScreenState();
}

class _DealerDashboardScreenState extends ConsumerState<DealerDashboardScreen> {
  int _selectedIndex = 0;
  FaultSeverity? _severityFilter;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final dealers = ref.watch(dealerLookupProvider);
    final ticketsAsync = ref.watch(ticketsStreamProvider);
    final faultsAsync = ref.watch(faultsStreamProvider);
    final dealer = user?.dealerId != null ? dealers[user!.dealerId!] : null;

    return AppShell(
      title: 'Dealer Service Operations',
      subtitle: dealer != null
          ? '${dealer.name} • ${dealer.city}'
          : 'Service Triage & SLA Queue',
      selectedIndex: _selectedIndex,
      onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
      onAlertAction: (alert) {
        if (alert.ticketId != null) {
          showTicketDetailDrawer(context, ticketId: alert.ticketId!);
        }
      },
      destinations: const [
        ShellNavDestination(
          label: 'Triage Queue',
          icon: Icons.build_circle_outlined,
          selectedIcon: Icons.build_circle_rounded,
        ),
        ShellNavDestination(
          label: 'Fault Events',
          icon: Icons.sensors_outlined,
          selectedIcon: Icons.sensors_rounded,
        ),
      ],
      body: ticketsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Failed to load service queue',
          subtitle: err.toString(),
        ),
        data: (tickets) {
          final criticalOpen = tickets
              .where(
                (t) =>
                    t.severity == FaultSeverity.critical &&
                    t.status != TicketStatus.resolved,
              )
              .length;
          final awaitingAck =
              tickets.where((t) => t.status == TicketStatus.open).length;
          final inProgress = tickets
              .where((t) => t.status == TicketStatus.inProgress)
              .length;
          final escalated = tickets.where((t) => t.escalationFlag).length;

          final filteredTickets = _severityFilter == null
              ? tickets
              : tickets
                  .where((t) => t.severity == _severityFilter)
                  .toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1320),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        final columns = w >= 1000 ? 4 : (w >= 540 ? 2 : 1);
                        final cardWidth = (w - (columns - 1) * 14) / columns;

                        return Wrap(
                          spacing: 14,
                          runSpacing: 14,
                          children: [
                            SizedBox(
                              width: cardWidth,
                              child: KpiCard(
                                title: 'Active Critical',
                                value: '$criticalOpen',
                                subtitle: 'Sorted to top of queue',
                                icon: Icons.crisis_alert_rounded,
                                accentColor: AppTheme.criticalColor,
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: KpiCard(
                                title: 'Awaiting Ack',
                                value: '$awaitingAck',
                                subtitle: '30-min SLA countdown active',
                                icon: Icons.timer_outlined,
                                accentColor: AppTheme.warningColor,
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: KpiCard(
                                title: 'In Repair Bay',
                                value: '$inProgress',
                                subtitle: 'Assigned to technicians',
                                icon: Icons.handyman_outlined,
                                accentColor: const Color(0xFF6366F1),
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: KpiCard(
                                title: 'Escalated',
                                value: '$escalated',
                                subtitle: 'Visible to Company Owner',
                                icon: Icons.trending_up_rounded,
                                accentColor: AppTheme.criticalColor,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 22),
                    if (_selectedIndex == 0) ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Severity Filter:',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          FilterChip(
                            label: Text('All (${tickets.length})'),
                            selected: _severityFilter == null,
                            onSelected: (_) =>
                                setState(() => _severityFilter = null),
                          ),
                          for (final sev in FaultSeverity.values.reversed)
                            FilterChip(
                              label: Text(sev.label),
                              selected: _severityFilter == sev,
                              onSelected: (_) => setState(
                                () => _severityFilter =
                                    _severityFilter == sev ? null : sev,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      DealerQueueTable(tickets: filteredTickets),
                    ] else ...[
                      _DealerFaultFeed(
                        faults: faultsAsync.valueOrNull ?? const [],
                      ),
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

class _DealerFaultFeed extends StatelessWidget {
  const _DealerFaultFeed({required this.faults});

  final List<FaultEvent> faults;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    if (faults.isEmpty) {
      return const Card(
        child: EmptyState(
          icon: Icons.sensors_off_outlined,
          title: 'No fault events logged',
          subtitle: 'Use "Simulate Fault" in the top bar to inject a DTC code.',
        ),
      );
    }

    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: faults.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final fault = faults[index];
          return ListTile(
            leading: Icon(
              fault.isCritical
                  ? Icons.error_outline
                  : Icons.warning_amber_rounded,
              color: fault.isCritical
                  ? AppTheme.criticalColor
                  : (fault.severity == FaultSeverity.warning
                      ? AppTheme.warningColor
                      : AppTheme.infoColor),
            ),
            title: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${fault.dtcCode} • ${fault.system}',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                StatusBadge.severity(fault.severity, compact: true),
                Chip(
                  label: Text(fault.source.label),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${fault.description}\nVIN: ${fault.vin} • ${DateFormatters.relativeAgo(fault.createdAt)}',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            isThreeLine: true,
          );
        },
      ),
    );
  }
}
