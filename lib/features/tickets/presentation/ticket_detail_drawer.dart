import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/status_badge.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../dealer_dashboard/presentation/widgets/sla_countdown_badge.dart';
import '../domain/support_ticket.dart';
import 'ticket_providers.dart';
import 'ticket_timeline.dart';

Future<void> showTicketDetailDrawer(
  BuildContext context, {
  required String ticketId,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Ticket Details',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) {
      return Align(
        alignment: Alignment.centerRight,
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          elevation: 8,
          child: SizedBox(
            width: MediaQuery.of(context).size.width > 560
                ? 500
                : MediaQuery.of(context).size.width,
            height: double.infinity,
            child: SafeArea(
              child: TicketDetailPanel(ticketId: ticketId),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}

class TicketDetailPanel extends ConsumerStatefulWidget {
  const TicketDetailPanel({required this.ticketId, super.key});

  final String ticketId;

  @override
  ConsumerState<TicketDetailPanel> createState() => _TicketDetailPanelState();
}

class _TicketDetailPanelState extends ConsumerState<TicketDetailPanel> {
  final _messageController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String ticketId) async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      await ref.read(ticketWorkflowServiceProvider).sendMessage(
            ticketId: ticketId,
            body: text,
          );
      _messageController.clear();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final tickets = ref.watch(ticketsStreamProvider).valueOrNull ?? const [];
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final matched = tickets.where((t) => t.ticketId == widget.ticketId);
    if (matched.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Ticket not found or inaccessible.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      );
    }

    final ticket = matched.first;
    final canManage = user != null && (user.isDealer || user.isOwner);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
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
                        if (ticket.escalationFlag)
                          const StatusBadge(
                            label: 'Escalated',
                            color: AppTheme.criticalColor,
                            icon: Icons.priority_high,
                            compact: true,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ticket.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Close drawer',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _MetaItem(
                      label: 'Vehicle VIN',
                      value: ticket.vin,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetaItem(
                      label: 'DTC Code',
                      value: ticket.dtcCode,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MetaItem(
                      label: 'Technician',
                      value: ticket.assignedTechName ?? 'Unassigned',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetaItem(
                      label: 'Service Slot',
                      value: ticket.serviceSlot != null
                          ? DateFormatters.shortDateTime(ticket.serviceSlot!)
                          : 'Not scheduled',
                    ),
                  ),
                ],
              ),
              if (ticket.slaDeadline != null &&
                  ticket.status == TicketStatus.open) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SlaCountdownBadge(ticket: ticket),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Description',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(ticket.description, style: textTheme.bodyMedium),
              if (ticket.mediaName != null && ticket.mediaName!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Chip(
                  avatar: const Icon(Icons.attachment, size: 16),
                  label: Text(ticket.mediaName!),
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Status Progress',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TicketTimeline(currentStatus: ticket.status),
              ),
              if (canManage) ...[
                const SizedBox(height: 18),
                DropdownButtonFormField<TicketStatus>(
                  key: ValueKey('status-${ticket.ticketId}-${ticket.status.value}'),
                  initialValue: ticket.status,
                  decoration: const InputDecoration(
                    labelText: 'Update Ticket Status',
                    prefixIcon: Icon(Icons.track_changes_outlined),
                  ),
                  items: TicketStatus.values
                      .map(
                        (s) => DropdownMenuItem<TicketStatus>(
                          value: s,
                          child: Text(s.label),
                        ),
                      )
                      .toList(),
                  onChanged: (status) {
                    if (status != null) {
                      ref
                          .read(ticketWorkflowServiceProvider)
                          .updateStatus(ticket, status);
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('tech-${ticket.ticketId}-${ticket.assignedTechId}'),
                  initialValue: ticket.assignedTechId,
                  decoration: const InputDecoration(
                    labelText: 'Assign Technician',
                    prefixIcon: Icon(Icons.engineering_outlined),
                  ),
                  hint: const Text('Select technician'),
                  items: AppConstants.dealerTechnicians
                      .map(
                        (tech) => DropdownMenuItem<String>(
                          value: tech['id'],
                          child: Text('${tech['name']} • ${tech['specialty']}'),
                        ),
                      )
                      .toList(),
                  onChanged: (techId) {
                    if (techId == null) return;
                    final tech = AppConstants.dealerTechnicians.firstWhere(
                      (t) => t['id'] == techId,
                    );
                    ref.read(ticketWorkflowServiceProvider).assignTechnician(
                          ticket: ticket,
                          techId: techId,
                          techName: tech['name']!,
                        );
                  },
                ),
              ],
              const SizedBox(height: 22),
              Text(
                'Message Thread (${ticket.messages.length})',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              if (ticket.messages.isEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'No messages yet. Start the conversation below.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                for (final msg in ticket.messages) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: msg.senderId == user?.id
                          ? colorScheme.primary.withAlpha(28)
                          : colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: msg.senderId == user?.id
                            ? colorScheme.primary.withAlpha(90)
                            : colorScheme.outlineVariant.withAlpha(140),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${msg.senderName} (${msg.senderRole})',
                                style: textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: msg.senderRole == 'system'
                                      ? AppTheme.warningColor
                                      : colorScheme.primary,
                                ),
                              ),
                            ),
                            Text(
                              DateFormatters.relativeAgo(msg.sentAt),
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(msg.body, style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Write a message to the thread...',
                  ),
                  onSubmitted: (_) => _sendMessage(ticket.ticketId),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Send message',
                onPressed:
                    _sending ? null : () => _sendMessage(ticket.ticketId),
                icon: _sending
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
