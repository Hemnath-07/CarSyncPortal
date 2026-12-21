class Dealer {
  const Dealer({
    required this.dealerId,
    required this.orgId,
    required this.name,
    required this.city,
    required this.serviceBayCount,
    required this.phone,
    required this.slaCompliancePercent,
  });

  final String dealerId;
  final String orgId;
  final String name;
  final String city;
  final int serviceBayCount;
  final String phone;
  final double slaCompliancePercent;

  Map<String, dynamic> toMap() {
    return {
      'dealerId': dealerId,
      'orgId': orgId,
      'name': name,
      'city': city,
      'serviceBayCount': serviceBayCount,
      'phone': phone,
      'slaCompliancePercent': slaCompliancePercent,
    };
  }

  factory Dealer.fromMap(Map<String, dynamic> map, {String? id}) {
    return Dealer(
      dealerId: (id ?? map['dealerId'] ?? '').toString(),
      orgId: (map['orgId'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      city: (map['city'] ?? '').toString(),
      serviceBayCount: (map['serviceBayCount'] is num)
          ? (map['serviceBayCount'] as num).toInt()
          : 4,
      phone: (map['phone'] ?? '').toString(),
      slaCompliancePercent: (map['slaCompliancePercent'] is num)
          ? (map['slaCompliancePercent'] as num).toDouble()
          : 92.0,
    );
  }
}
