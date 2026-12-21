import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../tickets/domain/support_ticket.dart';
import '../../../tickets/presentation/ticket_detail_drawer.dart';
import '../../../tickets/presentation/ticket_providers.dart';
import 'sla_countdown_badge.dart';

class DealerQueueTable extends ConsumerWidget {
  const DealerQueueTable({required this.tickets, super.key});

  final List<SupportTicket> tickets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    if (tickets.isEmpty) {
      return const Card(
        child: EmptyState(
          icon: Icons.task_alt_rounded,
          title: 'Service queue is clear',
          subtitle:
              'New OBD faults and customer issue reports will appear here sorted by severity.',
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final useCards = constraints.maxWidth < 760;

        if (useCards) {
          return Column(
            children: [
              for (final ticket in tickets) ...[
                _MobileTicketCard(ticket: ticket),
                const SizedBox(height: 12),
              ],
            ],
          );
        }

        return Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                headingRowColor: WidgetStatePropertyAll(
                  colorScheme.surfaceContainer,
                ),
                columnSpacing: 22,
                dataRowMinHeight: 62,
                dataRowMaxHeight: 74,
                columns: const [
                  DataColumn(label: Text('Ticket')),
                  DataColumn(label: Text('Severity')),
                  DataColumn(label: Text('VIN / DTC')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Technician')),
                  DataColumn(label: Text('SLA Escalation')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: tickets.map((ticket) {
                  return DataRow(
                    cells: [
                      DataCell(
                        InkWell(
                          onTap: () => showTicketDetailDrawer(
                            context,
                            ticketId: ticket.ticketId,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                ticket.ticketId,
                                style: textTheme.labelLarge?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                ticket.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      DataCell(
                        StatusBadge.severity(ticket.severity, compact: true),
                      ),
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              ticket.dtcCode,
                              style: textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              ticket.vin,
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        StatusBadge.ticketStatus(ticket.status, compact: true),
                      ),
                      DataCell(
                        Text(
                          ticket.assignedTechName ?? 'Unassigned',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: ticket.assignedTechName != null
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: ticket.assignedTechName != null
                                ? colorScheme.onSurface
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      DataCell(SlaCountdownBadge(ticket: ticket)),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (ticket.status == TicketStatus.open)
                              TextButton(
                                onPressed: () => ref
                                    .read(ticketWorkflowServiceProvider)
                                    .acknowledgeTicket(ticket),
                                child: const Text('Ack'),
                              ),
                            PopupMenuButton<String>(
                              tooltip: 'Assign technician',
                              icon: const Icon(
                                Icons.engineering_outlined,
                                size: 20,
                              ),
                              onSelected: (techId) {
                                final tech = AppConstants.dealerTechnicians
                                    .firstWhere((t) => t['id'] == techId);
                                ref
                                    .read(ticketWorkflowServiceProvider)
                                    .assignTechnician(
                                      ticket: ticket,
                                      techId: techId,
                                      techName: tech['name']!,
                                    );
                              },
                              itemBuilder: (context) =>
                                  AppConstants.dealerTechnicians
                                      .map(
                                        (t) => PopupMenuItem<String>(
                                          value: t['id'],
                                          child: Text(
                                            '${t['name']} (${t['specialty']})',
                                          ),
                                        ),
                                      )
                                      .toList(),
                            ),
                            IconButton(
                              tooltip: 'Open ticket drawer',
                              onPressed: () => showTicketDetailDrawer(
                                context,
                                ticketId: ticket.ticketId,
                              ),
                              icon: const Icon(
                                Icons.open_in_new_rounded,
                                size: 19,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MobileTicketCard extends ConsumerWidget {
  const _MobileTicketCard({required this.ticket});

  final SupportTicket ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showTicketDetailDrawer(context, ticketId: ticket.ticketId),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    ticket.ticketId,
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  StatusBadge.severity(ticket.severity, compact: true),
                  StatusBadge.ticketStatus(ticket.status, compact: true),
                  if (ticket.escalationFlag)
                    const StatusBadge(
                      label: 'Escalated',
                      color: AppTheme.criticalColor,
                      compact: true,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                ticket.title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${ticket.dtcCode} • VIN ${ticket.vin} • ${DateFormatters.relativeAgo(ticket.createdAt)}',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SlaCountdownBadge(ticket: ticket),
                  Text(
                    'Tech: ${ticket.assignedTechName ?? 'Unassigned'}',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (ticket.status == TicketStatus.open)
                    FilledButton.tonal(
                      onPressed: () => ref
                          .read(ticketWorkflowServiceProvider)
                          .acknowledgeTicket(ticket),
                      child: const Text('Acknowledge'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => showTicketDetailDrawer(
                      context,
                      ticketId: ticket.ticketId,
                    ),
                    icon: const Icon(Icons.forum_outlined, size: 16),
                    label: const Text('Open Drawer'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
