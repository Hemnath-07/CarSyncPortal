import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_badge.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../tickets/domain/support_ticket.dart';
import '../../tickets/presentation/ticket_detail_drawer.dart';
import '../../tickets/presentation/ticket_providers.dart';
import '../../tickets/presentation/ticket_timeline.dart';
import '../../vehicles/presentation/vehicle_providers.dart';
import 'widgets/report_issue_dialog.dart';
import 'widgets/service_slot_picker.dart';
import 'widgets/sos_sheet.dart';
import 'widgets/vehicle_health_card.dart';

class CustomerDashboardScreen extends ConsumerStatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  ConsumerState<CustomerDashboardScreen> createState() =>
      _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState
    extends ConsumerState<CustomerDashboardScreen> {
  int _selectedIndex = 0;
  String? _selectedVin;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final vehiclesAsync = ref.watch(vehiclesStreamProvider);
    final ticketsAsync = ref.watch(ticketsStreamProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppShell(
      title: 'Driver Support Portal',
      subtitle: 'Welcome back, ${user?.displayName ?? 'Driver'}',
      selectedIndex: _selectedIndex,
      onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
      destinations: const [
        ShellNavDestination(
          label: 'Overview',
          icon: Icons.directions_car_outlined,
          selectedIcon: Icons.directions_car_filled_rounded,
        ),
        ShellNavDestination(
          label: 'My Tickets',
          icon: Icons.confirmation_number_outlined,
          selectedIcon: Icons.confirmation_number_rounded,
        ),
        ShellNavDestination(
          label: 'Book Service',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month_rounded,
        ),
      ],
      body: vehiclesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load vehicle telemetry',
          subtitle: err.toString(),
        ),
        data: (vehicles) {
          if (vehicles.isEmpty) {
            return const EmptyState(
              icon: Icons.directions_car_outlined,
              title: 'No linked vehicles',
              subtitle: 'Ask your dealer to associate a VIN with your account.',
            );
          }

          final activeVehicle = vehicles.firstWhere(
            (v) => v.vin == _selectedVin,
            orElse: () => vehicles.first,
          );
          final tickets = ticketsAsync.valueOrNull ?? const <SupportTicket>[];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (vehicles.length > 1) ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: vehicles.map((v) {
                          return ChoiceChip(
                            avatar: const Icon(
                              Icons.directions_car_outlined,
                              size: 16,
                            ),
                            label: Text(v.model),
                            selected: v.vin == activeVehicle.vin,
                            onSelected: (_) =>
                                setState(() => _selectedVin = v.vin),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (_selectedIndex == 0) ...[
                      VehicleHealthCard(
                        vehicle: activeVehicle,
                        onReportIssue: () => showReportIssueDialog(
                          context,
                          vehicle: activeVehicle,
                        ),
                        onTriggerSos: () =>
                            showSosSheet(context, vehicle: activeVehicle),
                      ),
                      const SizedBox(height: 20),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 860;
                          final ticketSection = _CustomerTicketsSection(
                            tickets: tickets,
                            title: 'Active Support Timeline',
                            maxItems: 3,
                          );
                          final bookingSection =
                              ServiceSlotPicker(tickets: tickets);

                          if (wide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 6, child: ticketSection),
                                const SizedBox(width: 20),
                                Expanded(flex: 4, child: bookingSection),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              ticketSection,
                              const SizedBox(height: 20),
                              bookingSection,
                            ],
                          );
                        },
                      ),
                    ] else if (_selectedIndex == 1) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'My Support Tickets (${tickets.length})',
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: () => showReportIssueDialog(
                              context,
                              vehicle: activeVehicle,
                            ),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Report Issue'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _CustomerTicketsSection(
                        tickets: tickets,
                        title: null,
                      ),
                    ] else ...[
                      ServiceSlotPicker(tickets: tickets),
                      const SizedBox(height: 20),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              Icon(
                                Icons.sos_rounded,
                                color: colorScheme.error,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Need urgent roadside help?',
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      'Trigger an immediate SOS alert for your assigned dealer and 24/7 dispatch.',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              FilledButton(
                                onPressed: () => showSosSheet(
                                  context,
                                  vehicle: activeVehicle,
                                ),
                                child: const Text('Quick SOS'),
                              ),
                            ],
                          ),
                        ),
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

class _CustomerTicketsSection extends StatelessWidget {
  const _CustomerTicketsSection({
    required this.tickets,
    this.title,
    this.maxItems,
  });

  final List<SupportTicket> tickets;
  final String? title;
  final int? maxItems;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final items = maxItems != null ? tickets.take(maxItems!).toList() : tickets;

    if (items.isEmpty) {
      return const Card(
        child: EmptyState(
          icon: Icons.verified_outlined,
          title: 'All clear — no open tickets',
          subtitle: 'Use "Report an Issue" anytime if you notice an anomaly.',
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Text(
            title!,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
        ],
        for (final ticket in items) ...[
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () =>
                  showTicketDetailDrawer(context, ticketId: ticket.ticketId),
              child: Padding(
                padding: const EdgeInsets.all(18),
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
                      'VIN ${ticket.vin} • DTC ${ticket.dtcCode} • Updated ${DateFormatters.relativeAgo(ticket.updatedAt)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TicketTimeline(currentStatus: ticket.status),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => showTicketDetailDrawer(
                          context,
                          ticketId: ticket.ticketId,
                        ),
                        icon: const Icon(Icons.forum_outlined, size: 16),
                        label: Text(
                          'Open Thread (${ticket.messages.length})',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
