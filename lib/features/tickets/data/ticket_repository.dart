import '../domain/support_ticket.dart';
import '../domain/ticket_message.dart';

abstract class TicketRepository {
  Stream<List<SupportTicket>> watchTickets({
    required String orgId,
    String? dealerId,
    String? customerId,
  });

  Future<SupportTicket> createTicket(SupportTicket ticket);

  Future<void> updateTicketStatus({
    required String ticketId,
    required TicketStatus status,
    bool? escalationFlag,
  });

  Future<void> assignTechnician({
    required String ticketId,
    required String techId,
    required String techName,
  });

  Future<void> updateServiceSlot({
    required String ticketId,
    required DateTime serviceSlot,
  });

  Future<void> addMessage({
    required String ticketId,
    required TicketMessage message,
  });
}
