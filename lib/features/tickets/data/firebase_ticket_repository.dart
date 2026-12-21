import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/support_ticket.dart';
import '../domain/ticket_message.dart';
import 'ticket_repository.dart';

class FirebaseTicketRepository implements TicketRepository {
  FirebaseTicketRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Stream<List<SupportTicket>> watchTickets({
    required String orgId,
    String? dealerId,
    String? customerId,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(AppConstants.supportTicketsCollection)
        .where('orgId', isEqualTo: orgId);

    if (dealerId != null && dealerId.isNotEmpty) {
      query = query.where('dealerId', isEqualTo: dealerId);
    }
    if (customerId != null && customerId.isNotEmpty) {
      query = query.where('customerId', isEqualTo: customerId);
    }

    return query.orderBy('createdAt', descending: true).snapshots().map((snap) {
      final items = snap.docs
          .map((doc) => SupportTicket.fromMap(doc.data(), id: doc.id))
          .toList();
      items.sort((a, b) {
        final sev = b.severity.priorityRank.compareTo(a.severity.priorityRank);
        if (sev != 0) return sev;
        return b.createdAt.compareTo(a.createdAt);
      });
      return items;
    });
  }

  @override
  Future<SupportTicket> createTicket(SupportTicket ticket) async {
    await _firestore
        .collection(AppConstants.supportTicketsCollection)
        .doc(ticket.ticketId)
        .set({
      ...ticket.toMap(),
      'createdAt': Timestamp.fromDate(ticket.createdAt),
      'updatedAt': Timestamp.fromDate(ticket.updatedAt),
      if (ticket.serviceSlot != null)
        'serviceSlot': Timestamp.fromDate(ticket.serviceSlot!),
      if (ticket.slaDeadline != null)
        'slaDeadline': Timestamp.fromDate(ticket.slaDeadline!),
    });
    return ticket;
  }

  @override
  Future<void> updateTicketStatus({
    required String ticketId,
    required TicketStatus status,
    bool? escalationFlag,
  }) async {
    final updates = <String, dynamic>{
      'status': status.value,
      'updatedAt': Timestamp.now(),
      if (escalationFlag != null) 'escalationFlag': escalationFlag,
      if (status == TicketStatus.resolved && escalationFlag == null)
        'escalationFlag': false,
    };
    await _firestore
        .collection(AppConstants.supportTicketsCollection)
        .doc(ticketId)
        .update(updates);
  }

  @override
  Future<void> assignTechnician({
    required String ticketId,
    required String techId,
    required String techName,
  }) async {
    await _firestore
        .collection(AppConstants.supportTicketsCollection)
        .doc(ticketId)
        .update({
      'assignedTechId': techId,
      'assignedTechName': techName,
      'status': TicketStatus.acknowledged.value,
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Future<void> updateServiceSlot({
    required String ticketId,
    required DateTime serviceSlot,
  }) async {
    await _firestore
        .collection(AppConstants.supportTicketsCollection)
        .doc(ticketId)
        .update({
      'serviceSlot': Timestamp.fromDate(serviceSlot),
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Future<void> addMessage({
    required String ticketId,
    required TicketMessage message,
  }) async {
    await _firestore
        .collection(AppConstants.supportTicketsCollection)
        .doc(ticketId)
        .update({
      'messages': FieldValue.arrayUnion([message.toMap()]),
      'updatedAt': Timestamp.now(),
    });
  }
}
