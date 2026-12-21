import 'dart:async';

import '../../../data/demo_seed_data.dart';
import '../domain/support_ticket.dart';
import '../domain/ticket_message.dart';
import 'ticket_repository.dart';

class MockTicketRepository implements TicketRepository {
  MockTicketRepository()
      : _tickets = List<SupportTicket>.from(DemoSeedData.supportTickets());

  final List<SupportTicket> _tickets;
  final _controller = StreamController<List<SupportTicket>>.broadcast();

  @override
  Stream<List<SupportTicket>> watchTickets({
    required String orgId,
    String? dealerId,
    String? customerId,
  }) async* {
    yield _filter(orgId: orgId, dealerId: dealerId, customerId: customerId);
    yield* _controller.stream.map(
      (_) => _filter(orgId: orgId, dealerId: dealerId, customerId: customerId),
    );
  }

  @override
  Future<SupportTicket> createTicket(SupportTicket ticket) async {
    _tickets.insert(0, ticket);
    _emit();
    return ticket;
  }

  @override
  Future<void> updateTicketStatus({
    required String ticketId,
    required TicketStatus status,
    bool? escalationFlag,
  }) async {
    final index = _tickets.indexWhere((t) => t.ticketId == ticketId);
    if (index == -1) return;
    _tickets[index] = _tickets[index].copyWith(
      status: status,
      escalationFlag: escalationFlag ??
          (status == TicketStatus.resolved
              ? false
              : _tickets[index].escalationFlag),
      updatedAt: DateTime.now(),
    );
    _emit();
  }

  @override
  Future<void> assignTechnician({
    required String ticketId,
    required String techId,
    required String techName,
  }) async {
    final index = _tickets.indexWhere((t) => t.ticketId == ticketId);
    if (index == -1) return;
    final existing = _tickets[index];
    final nextStatus = existing.status == TicketStatus.open
        ? TicketStatus.acknowledged
        : existing.status;
    _tickets[index] = existing.copyWith(
      assignedTechId: techId,
      assignedTechName: techName,
      status: nextStatus,
      updatedAt: DateTime.now(),
    );
    _emit();
  }

  @override
  Future<void> updateServiceSlot({
    required String ticketId,
    required DateTime serviceSlot,
  }) async {
    final index = _tickets.indexWhere((t) => t.ticketId == ticketId);
    if (index == -1) return;
    _tickets[index] = _tickets[index].copyWith(
      serviceSlot: serviceSlot,
      updatedAt: DateTime.now(),
    );
    _emit();
  }

  @override
  Future<void> addMessage({
    required String ticketId,
    required TicketMessage message,
  }) async {
    final index = _tickets.indexWhere((t) => t.ticketId == ticketId);
    if (index == -1) return;
    final existing = _tickets[index];
    _tickets[index] = existing.copyWith(
      messages: [...existing.messages, message],
      updatedAt: DateTime.now(),
    );
    _emit();
  }

  void _emit() {
    _controller.add(List<SupportTicket>.unmodifiable(_tickets));
  }

  List<SupportTicket> _filter({
    required String orgId,
    String? dealerId,
    String? customerId,
  }) {
    final list = _tickets.where((t) {
      if (t.orgId != orgId) return false;
      if (dealerId != null && dealerId.isNotEmpty && t.dealerId != dealerId) {
        return false;
      }
      if (customerId != null &&
          customerId.isNotEmpty &&
          t.customerId != customerId) {
        return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      final sevCompare = b.severity.priorityRank.compareTo(a.severity.priorityRank);
      if (sevCompare != 0) return sevCompare;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  void dispose() {
    _controller.close();
  }
}
