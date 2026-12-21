import '../../faults/domain/fault_event.dart';
import 'ticket_message.dart';

enum TicketStatus {
  open('open', 'Open', 0),
  acknowledged('acknowledged', 'Dealer Acknowledged', 1),
  inProgress('in_progress', 'Repair In Progress', 2),
  resolved('resolved', 'Resolved', 3);

  const TicketStatus(this.value, this.label, this.stepIndex);

  final String value;
  final String label;
  final int stepIndex;

  static TicketStatus fromValue(String? raw) {
    return TicketStatus.values.firstWhere(
      (s) => s.value == raw?.toLowerCase(),
      orElse: () => TicketStatus.open,
    );
  }
}

class SupportTicket {
  const SupportTicket({
    required this.ticketId,
    required this.faultId,
    required this.vin,
    required this.customerId,
    required this.dealerId,
    required this.orgId,
    required this.severity,
    required this.dtcCode,
    required this.title,
    required this.description,
    required this.status,
    required this.escalationFlag,
    required this.createdAt,
    required this.updatedAt,
    this.assignedTechId,
    this.assignedTechName,
    this.serviceSlot,
    this.slaDeadline,
    this.mediaName,
    this.messages = const [],
  });

  final String ticketId;
  final String faultId;
  final String vin;
  final String customerId;
  final String dealerId;
  final String orgId;
  final FaultSeverity severity;
  final String dtcCode;
  final String title;
  final String description;
  final String? assignedTechId;
  final String? assignedTechName;
  final DateTime? serviceSlot;
  final bool escalationFlag;
  final TicketStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? slaDeadline;
  final String? mediaName;
  final List<TicketMessage> messages;

  bool get isSlaBreached {
    if (status != TicketStatus.open || severity != FaultSeverity.critical) {
      return false;
    }
    if (escalationFlag) return true;
    if (slaDeadline == null) return false;
    return DateTime.now().isAfter(slaDeadline!);
  }

  Map<String, dynamic> toMap() {
    return {
      'ticketId': ticketId,
      'faultId': faultId,
      'vin': vin,
      'customerId': customerId,
      'dealerId': dealerId,
      'orgId': orgId,
      'severity': severity.value,
      'dtcCode': dtcCode,
      'title': title,
      'description': description,
      'assignedTechId': assignedTechId,
      'assignedTechName': assignedTechName,
      'serviceSlot': serviceSlot?.toIso8601String(),
      'escalationFlag': escalationFlag,
      'status': status.value,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'slaDeadline': slaDeadline?.toIso8601String(),
      'mediaName': mediaName,
      'messages': messages.map((m) => m.toMap()).toList(),
    };
  }

  factory SupportTicket.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawMessages = map['messages'];
    final parsedMessages = rawMessages is List
        ? rawMessages
            .whereType<Map<String, dynamic>>()
            .map(TicketMessage.fromMap)
            .toList()
        : <TicketMessage>[];

    return SupportTicket(
      ticketId: (id ?? map['ticketId'] ?? '').toString(),
      faultId: (map['faultId'] ?? '').toString(),
      vin: (map['vin'] ?? '').toString(),
      customerId: (map['customerId'] ?? '').toString(),
      dealerId: (map['dealerId'] ?? '').toString(),
      orgId: (map['orgId'] ?? '').toString(),
      severity: FaultSeverity.fromValue(map['severity']?.toString()),
      dtcCode: (map['dtcCode'] ?? 'MANUAL').toString(),
      title: (map['title'] ?? 'Support Request').toString(),
      description: (map['description'] ?? '').toString(),
      assignedTechId: map['assignedTechId']?.toString(),
      assignedTechName: map['assignedTechName']?.toString(),
      serviceSlot: _parseNullableDate(map['serviceSlot']),
      escalationFlag: map['escalationFlag'] == true,
      status: TicketStatus.fromValue(map['status']?.toString()),
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
      slaDeadline: _parseNullableDate(map['slaDeadline']),
      mediaName: map['mediaName']?.toString(),
      messages: parsedMessages,
    );
  }

  SupportTicket copyWith({
    String? ticketId,
    String? faultId,
    String? vin,
    String? customerId,
    String? dealerId,
    String? orgId,
    FaultSeverity? severity,
    String? dtcCode,
    String? title,
    String? description,
    String? assignedTechId,
    String? assignedTechName,
    DateTime? serviceSlot,
    bool? escalationFlag,
    TicketStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? slaDeadline,
    String? mediaName,
    List<TicketMessage>? messages,
  }) {
    return SupportTicket(
      ticketId: ticketId ?? this.ticketId,
      faultId: faultId ?? this.faultId,
      vin: vin ?? this.vin,
      customerId: customerId ?? this.customerId,
      dealerId: dealerId ?? this.dealerId,
      orgId: orgId ?? this.orgId,
      severity: severity ?? this.severity,
      dtcCode: dtcCode ?? this.dtcCode,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedTechId: assignedTechId ?? this.assignedTechId,
      assignedTechName: assignedTechName ?? this.assignedTechName,
      serviceSlot: serviceSlot ?? this.serviceSlot,
      escalationFlag: escalationFlag ?? this.escalationFlag,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      slaDeadline: slaDeadline ?? this.slaDeadline,
      mediaName: mediaName ?? this.mediaName,
      messages: messages ?? this.messages,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    try {
      return (value as dynamic).toDate() as DateTime;
    } catch (_) {
      return DateTime.now();
    }
  }

  static DateTime? _parseNullableDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    try {
      return (value as dynamic).toDate() as DateTime;
    } catch (_) {
      return null;
    }
  }
}
