import 'package:flutter/material.dart';

import '../../features/faults/domain/fault_event.dart';
import '../../features/tickets/domain/support_ticket.dart';
import '../../features/vehicles/domain/vehicle.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.label,
    required this.color,
    this.icon,
    this.compact = false,
    super.key,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool compact;

  factory StatusBadge.severity(FaultSeverity severity, {bool compact = false}) {
    final color = switch (severity) {
      FaultSeverity.critical => AppTheme.criticalColor,
      FaultSeverity.warning => AppTheme.warningColor,
      FaultSeverity.info => AppTheme.infoColor,
    };
    final icon = switch (severity) {
      FaultSeverity.critical => Icons.error_outline,
      FaultSeverity.warning => Icons.warning_amber_rounded,
      FaultSeverity.info => Icons.info_outline,
    };
    return StatusBadge(
      label: severity.label,
      color: color,
      icon: icon,
      compact: compact,
    );
  }

  factory StatusBadge.ticketStatus(TicketStatus status, {bool compact = false}) {
    final color = switch (status) {
      TicketStatus.open => AppTheme.criticalColor,
      TicketStatus.acknowledged => AppTheme.warningColor,
      TicketStatus.inProgress => const Color(0xFF6366F1),
      TicketStatus.resolved => AppTheme.successColor,
    };
    return StatusBadge(
      label: status.label,
      color: color,
      compact: compact,
    );
  }

  factory StatusBadge.health(VehicleHealthStatus status, {bool compact = false}) {
    final color = switch (status) {
      VehicleHealthStatus.healthy => AppTheme.successColor,
      VehicleHealthStatus.attention => AppTheme.warningColor,
      VehicleHealthStatus.critical => AppTheme.criticalColor,
    };
    final icon = switch (status) {
      VehicleHealthStatus.healthy => Icons.check_circle_outline,
      VehicleHealthStatus.attention => Icons.warning_amber_rounded,
      VehicleHealthStatus.critical => Icons.report_gmailerrorred,
    };
    return StatusBadge(
      label: status.label,
      color: color,
      icon: icon,
      compact: compact,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(32),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withAlpha(110)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 12 : 14, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
