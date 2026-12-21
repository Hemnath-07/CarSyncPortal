enum VehicleHealthStatus {
  healthy('healthy', 'Healthy'),
  attention('attention', 'Attention'),
  critical('critical', 'Critical');

  const VehicleHealthStatus(this.value, this.label);

  final String value;
  final String label;

  static VehicleHealthStatus fromValue(String? raw) {
    return VehicleHealthStatus.values.firstWhere(
      (s) => s.value == raw?.toLowerCase(),
      orElse: () => VehicleHealthStatus.healthy,
    );
  }
}

class Vehicle {
  const Vehicle({
    required this.vin,
    required this.orgId,
    required this.dealerId,
    required this.customerId,
    required this.model,
    required this.warrantyExpiry,
    required this.lastHealthStatus,
    this.year = 2025,
    this.mileageKm = 18420,
    this.lastDtcCode,
    this.batteryPercent,
    this.customerName = '',
    this.plateNumber = '',
  });

  final String vin;
  final String orgId;
  final String dealerId;
  final String customerId;
  final String model;
  final DateTime warrantyExpiry;
  final VehicleHealthStatus lastHealthStatus;
  final int year;
  final int mileageKm;
  final String? lastDtcCode;
  final int? batteryPercent;
  final String customerName;
  final String plateNumber;

  bool get isWarrantyActive => warrantyExpiry.isAfter(DateTime.now());

  Map<String, dynamic> toMap() {
    return {
      'vin': vin,
      'orgId': orgId,
      'dealerId': dealerId,
      'customerId': customerId,
      'model': model,
      'warrantyExpiry': warrantyExpiry.toIso8601String(),
      'lastHealthStatus': lastHealthStatus.value,
      'year': year,
      'mileageKm': mileageKm,
      'lastDtcCode': lastDtcCode,
      'batteryPercent': batteryPercent,
      'customerName': customerName,
      'plateNumber': plateNumber,
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map, {String? id}) {
    return Vehicle(
      vin: (id ?? map['vin'] ?? '').toString(),
      orgId: (map['orgId'] ?? '').toString(),
      dealerId: (map['dealerId'] ?? '').toString(),
      customerId: (map['customerId'] ?? '').toString(),
      model: (map['model'] ?? 'Unknown Model').toString(),
      warrantyExpiry: _parseDate(map['warrantyExpiry']),
      lastHealthStatus:
          VehicleHealthStatus.fromValue(map['lastHealthStatus']?.toString()),
      year: (map['year'] is num) ? (map['year'] as num).toInt() : 2025,
      mileageKm:
          (map['mileageKm'] is num) ? (map['mileageKm'] as num).toInt() : 0,
      lastDtcCode: map['lastDtcCode']?.toString(),
      batteryPercent: (map['batteryPercent'] is num)
          ? (map['batteryPercent'] as num).toInt()
          : null,
      customerName: (map['customerName'] ?? '').toString(),
      plateNumber: (map['plateNumber'] ?? '').toString(),
    );
  }

  Vehicle copyWith({
    String? vin,
    String? orgId,
    String? dealerId,
    String? customerId,
    String? model,
    DateTime? warrantyExpiry,
    VehicleHealthStatus? lastHealthStatus,
    int? year,
    int? mileageKm,
    String? lastDtcCode,
    int? batteryPercent,
    String? customerName,
    String? plateNumber,
  }) {
    return Vehicle(
      vin: vin ?? this.vin,
      orgId: orgId ?? this.orgId,
      dealerId: dealerId ?? this.dealerId,
      customerId: customerId ?? this.customerId,
      model: model ?? this.model,
      warrantyExpiry: warrantyExpiry ?? this.warrantyExpiry,
      lastHealthStatus: lastHealthStatus ?? this.lastHealthStatus,
      year: year ?? this.year,
      mileageKm: mileageKm ?? this.mileageKm,
      lastDtcCode: lastDtcCode ?? this.lastDtcCode,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      customerName: customerName ?? this.customerName,
      plateNumber: plateNumber ?? this.plateNumber,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ??
          DateTime.now().add(const Duration(days: 365));
    }
    try {
      return (value as dynamic).toDate() as DateTime;
    } catch (_) {
      return DateTime.now().add(const Duration(days: 365));
    }
  }
}
