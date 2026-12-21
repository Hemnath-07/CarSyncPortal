class Organization {
  const Organization({
    required this.orgId,
    required this.name,
    required this.supportEmail,
    required this.slaTargetPercent,
    required this.createdAt,
  });

  final String orgId;
  final String name;
  final String supportEmail;
  final double slaTargetPercent;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'orgId': orgId,
      'name': name,
      'supportEmail': supportEmail,
      'slaTargetPercent': slaTargetPercent,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Organization.fromMap(Map<String, dynamic> map, {String? id}) {
    return Organization(
      orgId: (id ?? map['orgId'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      supportEmail: (map['supportEmail'] ?? '').toString(),
      slaTargetPercent: (map['slaTargetPercent'] is num)
          ? (map['slaTargetPercent'] as num).toDouble()
          : 95.0,
      createdAt: _parseDate(map['createdAt']),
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
