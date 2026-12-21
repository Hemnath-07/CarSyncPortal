import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../faults/domain/fault_event.dart';
import '../../../tickets/domain/support_ticket.dart';
import '../../../tickets/presentation/ticket_detail_drawer.dart';
import '../../../vehicles/domain/dealer.dart';

class EscalationTable extends StatelessWidget {
  const EscalationTable({
    required this.tickets,
    required this.faults,
    required this.dealerLookup,
    super.key,
  });

  final List<SupportTicket> tickets;
  final List<FaultEvent> faults;
  final Map<String, Dealer> dealerLookup;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    // Count occurrences of each DTC code across distinct vehicles/events
    // to highlight recurring issues across the fleet.
    final dtcFrequency = <String, int>{};
    for (final fault in faults) {
      dtcFrequency[fault.dtcCode] = (dtcFrequency[fault.dtcCode] ?? 0) + 1;
    }

    final escalated = tickets
        .where((t) => t.escalationFlag || t.severity == FaultSeverity.critical)
        .toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              spacing: 12,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Multi-Dealer Escalation Queue',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Highlights recurring DTC codes across vehicles & SLA escalations',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                StatusBadge(
                  label: '${escalated.length} Escalated / Critical',
                  color: AppTheme.criticalColor,
                  icon: Icons.warning_amber_rounded,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (escalated.isEmpty)
            const EmptyState(
              icon: Icons.verified_outlined,
              title: 'No escalated issues',
              subtitle: 'All dealerships are operating within SLA targets.',
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      headingRowColor: WidgetStatePropertyAll(
                        colorScheme.surfaceContainer,
                      ),
                      dataRowMinHeight: 60,
                      dataRowMaxHeight: 72,
                      columns: const [
                        DataColumn(label: Text('Ticket')),
                        DataColumn(label: Text('Dealer')),
                        DataColumn(label: Text('VIN')),
                        DataColumn(label: Text('DTC Code')),
                        DataColumn(label: Text('Recurrence')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Opened')),
                      ],
                      rows: escalated.map((ticket) {
                        final dealerName =
                            dealerLookup[ticket.dealerId]?.name ??
                                ticket.dealerId;
                        final count = dtcFrequency[ticket.dtcCode] ?? 1;
                        final isRecurring = count >= 2;

                        return DataRow(
                          color: isRecurring
                              ? WidgetStatePropertyAll(
                                  AppTheme.criticalColor.withAlpha(14),
                                )
                              : null,
                          cells: [
                            DataCell(
                              InkWell(
                                onTap: () => showTicketDetailDrawer(
                                  context,
                                  ticketId: ticket.ticketId,
                                ),
                                child: Text(
                                  ticket.ticketId,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(Text(dealerName)),
                            DataCell(
                              Text(
                                ticket.vin,
                                style: textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                ticket.dtcCode,
                                style: textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: isRecurring
                                      ? AppTheme.criticalColor
                                      : null,
                                ),
                              ),
                            ),
                            DataCell(
                              isRecurring
                                  ? StatusBadge(
                                      label: 'Recurring (${count}x)',
                                      color: AppTheme.criticalColor,
                                      icon: Icons.repeat_rounded,
                                      compact: true,
                                    )
                                  : const StatusBadge(
                                      label: 'Single Event',
                                      color: AppTheme.infoColor,
                                      compact: true,
                                    ),
                            ),
                            DataCell(
                              StatusBadge.ticketStatus(
                                ticket.status,
                                compact: true,
                              ),
                            ),
                            DataCell(
                              Text(
                                DateFormatters.relativeAgo(ticket.createdAt),
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
