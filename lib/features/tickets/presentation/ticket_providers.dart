import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories_provider.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../faults/domain/fault_event.dart';
import '../domain/support_ticket.dart';
import '../domain/ticket_message.dart';

final ticketsStreamProvider = StreamProvider<List<SupportTicket>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);

  return ref.watch(ticketRepositoryProvider).watchTickets(
        orgId: user.orgId,
        dealerId: user.isDealer ? user.dealerId : null,
        customerId: user.isCustomer ? (user.customerId ?? user.id) : null,
      );
});

class TicketWorkflowService {
  TicketWorkflowService(this._ref);

  final Ref _ref;

  Future<void> acknowledgeTicket(SupportTicket ticket) async {
    await _ref.read(ticketRepositoryProvider).updateTicketStatus(
          ticketId: ticket.ticketId,
          status: TicketStatus.acknowledged,
        );
    if (ticket.faultId.isNotEmpty) {
      await _ref.read(faultRepositoryProvider).updateFaultStatus(
            faultId: ticket.faultId,
            status: FaultStatus.acknowledged,
          );
    }
  }

  Future<void> updateStatus(
    SupportTicket ticket,
    TicketStatus status,
  ) async {
    await _ref.read(ticketRepositoryProvider).updateTicketStatus(
          ticketId: ticket.ticketId,
          status: status,
        );
    if (ticket.faultId.isNotEmpty) {
      final faultStatus = switch (status) {
        TicketStatus.open => FaultStatus.open,
        TicketStatus.acknowledged => FaultStatus.acknowledged,
        TicketStatus.inProgress => FaultStatus.acknowledged,
        TicketStatus.resolved => FaultStatus.resolved,
      };
      await _ref.read(faultRepositoryProvider).updateFaultStatus(
            faultId: ticket.faultId,
            status: faultStatus,
          );
    }
  }

  Future<void> assignTechnician({
    required SupportTicket ticket,
    required String techId,
    required String techName,
  }) async {
    await _ref.read(ticketRepositoryProvider).assignTechnician(
          ticketId: ticket.ticketId,
          techId: techId,
          techName: techName,
        );
    if (ticket.faultId.isNotEmpty && ticket.status == TicketStatus.open) {
      await _ref.read(faultRepositoryProvider).updateFaultStatus(
            faultId: ticket.faultId,
            status: FaultStatus.acknowledged,
          );
    }
  }

  Future<void> bookServiceSlot({
    required String ticketId,
    required DateTime serviceSlot,
  }) async {
    await _ref.read(ticketRepositoryProvider).updateServiceSlot(
          ticketId: ticketId,
          serviceSlot: serviceSlot,
        );
  }

  Future<void> sendMessage({
    required String ticketId,
    required String body,
  }) async {
    final user = _ref.read(currentUserProvider);
    if (user == null || body.trim().isEmpty) return;

    final message = TicketMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
      senderId: user.id,
      senderName: user.displayName,
      senderRole: user.role.value,
      body: body.trim(),
      sentAt: DateTime.now(),
    );
    await _ref.read(ticketRepositoryProvider).addMessage(
          ticketId: ticketId,
          message: message,
        );
  }
}

final ticketWorkflowServiceProvider = Provider<TicketWorkflowService>(
  TicketWorkflowService.new,
);
