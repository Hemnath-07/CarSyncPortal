import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../faults/domain/fault_event.dart';
import '../../../tickets/domain/support_ticket.dart';

class SlaCountdownBadge extends StatefulWidget {
  const SlaCountdownBadge({required this.ticket, super.key});

  final SupportTicket ticket;

  @override
  State<SlaCountdownBadge> createState() => _SlaCountdownBadgeState();
}

class _SlaCountdownBadgeState extends State<SlaCountdownBadge> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant SlaCountdownBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTimer();
  }

  void _syncTimer() {
    final shouldTick = widget.ticket.severity == FaultSeverity.critical &&
        widget.ticket.status == TicketStatus.open &&
        widget.ticket.slaDeadline != null;

    if (shouldTick && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!shouldTick && _timer != null) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;
    if (ticket.status != TicketStatus.open) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.successColor.withAlpha(24),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'SLA Met',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppTheme.successColor,
          ),
        ),
      );
    }

    if (ticket.slaDeadline == null) {
      return const Text('—', style: TextStyle(fontSize: 12));
    }

    final remaining = ticket.slaDeadline!.difference(DateTime.now());
    final isUrgent = remaining.isNegative || remaining.inMinutes < 10;
    final color = isUrgent ? AppTheme.criticalColor : AppTheme.warningColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(110)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            remaining.isNegative
                ? Icons.warning_rounded
                : Icons.timer_outlined,
            size: 13,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            DateFormatters.formatCountdown(remaining),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
