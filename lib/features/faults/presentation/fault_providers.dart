import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/repositories_provider.dart';
import '../../auth/domain/user_role.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notifications/domain/portal_alert.dart';
import '../../notifications/presentation/notification_providers.dart';
import '../../tickets/domain/support_ticket.dart';
import '../../tickets/domain/ticket_message.dart';
import '../../vehicles/domain/vehicle.dart';
import '../domain/dtc_catalog.dart';
import '../domain/fault_event.dart';

final faultsStreamProvider = StreamProvider<List<FaultEvent>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);

  return ref.watch(faultRepositoryProvider).watchFaults(
        orgId: user.orgId,
        dealerId: user.isDealer ? user.dealerId : null,
        customerId: user.isCustomer ? (user.customerId ?? user.id) : null,
      );
});

class FaultWorkflowService {
  FaultWorkflowService(this._ref);

  final Ref _ref;
  final _random = Random();

  /// Logs a fault event (OBD simulation or manual customer report).
  ///
  /// When [severity] is `critical` or [alwaysCreateTicket] is true,
  /// automatically creates a linked [SupportTicket] and surfaces an
  /// alert banner for both the assigned dealer and the owner escalation queue.
  Future<({FaultEvent fault, SupportTicket? ticket})> triggerFault({
    required Vehicle vehicle,
    required String dtcCode,
    required FaultSeverity severity,
    required FaultSource source,
    String? customDescription,
    String? system,
    String? mediaName,
    String? mediaUrl,
    bool alwaysCreateTicket = false,
  }) async {
    final now = DateTime.now();
    final template = DtcCatalog.lookup(dtcCode);
    final suffix = (1000 + _random.nextInt(8999)).toString();
    final faultId = 'flt-${now.millisecondsSinceEpoch}-$suffix';
    final description = (customDescription != null && customDescription.trim().isNotEmpty)
        ? customDescription.trim()
        : (template?.description ?? 'Diagnostic trouble code $dtcCode reported.');

    final fault = FaultEvent(
      faultId: faultId,
      vin: vehicle.vin,
      orgId: vehicle.orgId,
      dealerId: vehicle.dealerId,
      customerId: vehicle.customerId,
      severity: severity,
      dtcCode: dtcCode.trim().toUpperCase(),
      source: source,
      status: FaultStatus.open,
      system: system ?? template?.system ?? 'General Diagnostics',
      description: description,
      mediaUrl: mediaUrl,
      createdAt: now,
    );

    await _ref.read(faultRepositoryProvider).logFaultEvent(fault);

    final healthStatus = switch (severity) {
      FaultSeverity.critical => VehicleHealthStatus.critical,
      FaultSeverity.warning => VehicleHealthStatus.attention,
      FaultSeverity.info => VehicleHealthStatus.healthy,
    };

    await _ref.read(vehicleRepositoryProvider).updateVehicleHealth(
          vin: vehicle.vin,
          status: healthStatus,
          lastDtcCode: fault.dtcCode,
        );

    SupportTicket? createdTicket;
    final shouldCreateTicket = severity == FaultSeverity.critical || alwaysCreateTicket;

    if (shouldCreateTicket) {
      final ticketId = 'TKT-$suffix';
      final isCritical = severity == FaultSeverity.critical;
      createdTicket = SupportTicket(
        ticketId: ticketId,
        faultId: faultId,
        vin: vehicle.vin,
        customerId: vehicle.customerId,
        dealerId: vehicle.dealerId,
        orgId: vehicle.orgId,
        severity: severity,
        dtcCode: fault.dtcCode,
        title: template != null
            ? '${template.title} (${fault.dtcCode})'
            : '${severity.label} Issue Report (${fault.dtcCode})',
        description: description,
        status: TicketStatus.open,
        escalationFlag: isCritical,
        slaDeadline: isCritical
            ? now.add(AppConstants.criticalSlaDuration)
            : null,
        mediaName: mediaName,
        createdAt: now,
        updatedAt: now,
        messages: [
          TicketMessage(
            id: 'msg-${now.millisecondsSinceEpoch}',
            senderId: source == FaultSource.obd ? 'system' : vehicle.customerId,
            senderName: source == FaultSource.obd
                ? 'CarSync Telemetry'
                : (vehicle.customerName.isNotEmpty
                    ? vehicle.customerName
                    : 'Customer'),
            senderRole: source == FaultSource.obd ? 'system' : 'customer',
            body: isCritical
                ? 'Auto-created from critical ${source.label} event ${fault.dtcCode}. Dealer SLA countdown started (30 min).'
                : 'Support ticket opened from ${source.label} submission.',
            sentAt: now,
          ),
        ],
      );

      await _ref.read(ticketRepositoryProvider).createTicket(createdTicket);
    }

    if (severity == FaultSeverity.critical) {
      _ref.read(alertsProvider.notifier).pushAlert(
            PortalAlert(
              id: 'alt-${now.millisecondsSinceEpoch}',
              title: 'Critical Fault ${fault.dtcCode} — Auto-Escalated',
              message:
                  '${vehicle.model} (${vehicle.vin}) triggered ${fault.dtcCode}. Ticket ${createdTicket?.ticketId ?? ''} routed to dealer & owner escalation queue.',
              level: AlertLevel.critical,
              createdAt: now,
              targetRoles: const [UserRole.dealer, UserRole.owner],
              dealerId: vehicle.dealerId,
              vin: vehicle.vin,
              dtcCode: fault.dtcCode,
              ticketId: createdTicket?.ticketId,
            ),
          );
    } else if (severity == FaultSeverity.warning) {
      _ref.read(alertsProvider.notifier).pushAlert(
            PortalAlert(
              id: 'alt-${now.millisecondsSinceEpoch}',
              title: 'Warning Alert ${fault.dtcCode}',
              message:
                  '${vehicle.model} (${vehicle.vin}) logged a ${source.label} warning requiring review.',
              level: AlertLevel.warning,
              createdAt: now,
              targetRoles: const [UserRole.dealer],
              dealerId: vehicle.dealerId,
              vin: vehicle.vin,
              dtcCode: fault.dtcCode,
              ticketId: createdTicket?.ticketId,
            ),
          );
    }

    return (fault: fault, ticket: createdTicket);
  }
}

final faultWorkflowServiceProvider = Provider<FaultWorkflowService>(
  FaultWorkflowService.new,
);
