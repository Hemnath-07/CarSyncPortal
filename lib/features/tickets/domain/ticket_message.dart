class TicketMessage {
  const TicketMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.body,
    required this.sentAt,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String body;
  final DateTime sentAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole,
      'body': body,
      'sentAt': sentAt.toIso8601String(),
    };
  }

  factory TicketMessage.fromMap(Map<String, dynamic> map) {
    return TicketMessage(
      id: (map['id'] ?? '').toString(),
      senderId: (map['senderId'] ?? '').toString(),
      senderName: (map['senderName'] ?? 'User').toString(),
      senderRole: (map['senderRole'] ?? 'customer').toString(),
      body: (map['body'] ?? '').toString(),
      sentAt: _parseDate(map['sentAt']),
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
}
