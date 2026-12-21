import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../tickets/domain/support_ticket.dart';
import '../../../tickets/presentation/ticket_providers.dart';

class ServiceSlotPicker extends ConsumerStatefulWidget {
  const ServiceSlotPicker({
    required this.tickets,
    super.key,
  });

  final List<SupportTicket> tickets;

  @override
  ConsumerState<ServiceSlotPicker> createState() => _ServiceSlotPickerState();
}

class _ServiceSlotPickerState extends ConsumerState<ServiceSlotPicker> {
  String? _selectedTicketId;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedSlot = AppConstants.availableTimeSlots.first;
  bool _saving = false;

  DateTime _combineDateAndSlot(DateTime date, String slot) {
    final parts = slot.split(' ');
    final hm = parts.first.split(':');
    var hour = int.parse(hm[0]);
    final minute = int.parse(hm[1]);
    final isPm = parts.length > 1 && parts[1] == 'PM';
    if (isPm && hour != 12) hour += 12;
    if (!isPm && hour == 12) hour = 0;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 45)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _confirmBooking(SupportTicket ticket) async {
    setState(() => _saving = true);
    try {
      final slotDateTime = _combineDateAndSlot(_selectedDate, _selectedSlot);
      await ref.read(ticketWorkflowServiceProvider).bookServiceSlot(
            ticketId: ticket.ticketId,
            serviceSlot: slotDateTime,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Booked ${DateFormatters.shortDateTime(slotDateTime)} for ${ticket.ticketId}.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final openTickets = widget.tickets
        .where((t) => t.status != TicketStatus.resolved)
        .toList();

    if (openTickets.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(Icons.event_available, color: colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'No open service tickets require a bay appointment right now.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final activeTicket = openTickets.firstWhere(
      (t) => t.ticketId == _selectedTicketId,
      orElse: () => openTickets.first,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_month_rounded, color: colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Service Slot Booking',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Pick a preferred dealer bay time for your active ticket.',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey(activeTicket.ticketId),
              initialValue: activeTicket.ticketId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Linked Ticket',
                prefixIcon: Icon(Icons.confirmation_number_outlined),
              ),
              items: openTickets
                  .map(
                    (t) => DropdownMenuItem<String>(
                      value: t.ticketId,
                      child: Text(
                        '${t.ticketId} — ${t.title}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _selectedTicketId = value),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.date_range_outlined),
              label: Text(
                'Service Date: ${DateFormatters.shortDate(_selectedDate)}',
              ),
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Available Time Slots',
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.availableTimeSlots.map((slot) {
                return ChoiceChip(
                  label: Text(slot),
                  selected: _selectedSlot == slot,
                  onSelected: (_) => setState(() => _selectedSlot = slot),
                );
              }).toList(),
            ),
            if (activeTicket.serviceSlot != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withAlpha(24),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.event_note_outlined,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Currently booked: ${DateFormatters.shortDateTime(activeTicket.serviceSlot!)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _saving ? null : () => _confirmBooking(activeTicket),
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: Text(
                _saving ? 'Booking...' : 'Confirm Service Slot',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
