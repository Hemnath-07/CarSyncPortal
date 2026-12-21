enum FaultSeverity {
  info('info', 'Info', 1),
  warning('warning', 'Warning', 2),
  critical('critical', 'Critical', 3);

  const FaultSeverity(this.value, this.label, this.priorityRank);

  final String value;
  final String label;
  final int priorityRank;

  static FaultSeverity fromValue(String? raw) {
    return FaultSeverity.values.firstWhere(
      (s) => s.value == raw?.toLowerCase(),
      orElse: () => FaultSeverity.info,
    );
  }
}

enum FaultSource {
  obd('obd', 'OBD-II'),
  manual('manual', 'Manual Report');

  const FaultSource(this.value, this.label);

  final String value;
  final String label;

  static FaultSource fromValue(String? raw) {
    return FaultSource.values.firstWhere(
      (s) => s.value == raw?.toLowerCase(),
      orElse: () => FaultSource.obd,
    );
  }
}

enum FaultStatus {
  open('open', 'Open'),
  acknowledged('acknowledged', 'Acknowledged'),
  resolved('resolved', 'Resolved');

  const FaultStatus(this.value, this.label);

  final String value;
  final String label;

  static FaultStatus fromValue(String? raw) {
    return FaultStatus.values.firstWhere(
      (s) => s.value == raw?.toLowerCase(),
      orElse: () => FaultStatus.open,
    );
  }
}

class FaultEvent {
  const FaultEvent({
    required this.faultId,
    required this.vin,
    required this.severity,
    required this.dtcCode,
    required this.source,
    required this.status,
    required this.createdAt,
    required this.orgId,
    required this.dealerId,
    this.customerId = '',
    this.description = '',
    this.system = 'Powertrain',
    this.mediaUrl,
  });

  final String faultId;
  final String vin;
  final FaultSeverity severity;
  final String dtcCode;
  final FaultSource source;
  final FaultStatus status;
  final DateTime createdAt;
  final String orgId;
  final String dealerId;
  final String customerId;
  final String description;
  final String system;
  final String? mediaUrl;

  bool get isCritical => severity == FaultSeverity.critical;

  Map<String, dynamic> toMap() {
    return {
      'faultId': faultId,
      'vin': vin,
      'severity': severity.value,
      'dtcCode': dtcCode,
      'source': source.value,
      'status': status.value,
      'createdAt': createdAt.toIso8601String(),
      'orgId': orgId,
      'dealerId': dealerId,
      'customerId': customerId,
      'description': description,
      'system': system,
      'mediaUrl': mediaUrl,
    };
  }

  factory FaultEvent.fromMap(Map<String, dynamic> map, {String? id}) {
    return FaultEvent(
      faultId: (id ?? map['faultId'] ?? '').toString(),
      vin: (map['vin'] ?? '').toString(),
      severity: FaultSeverity.fromValue(map['severity']?.toString()),
      dtcCode: (map['dtcCode'] ?? 'P0000').toString(),
      source: FaultSource.fromValue(map['source']?.toString()),
      status: FaultStatus.fromValue(map['status']?.toString()),
      createdAt: _parseDate(map['createdAt']),
      orgId: (map['orgId'] ?? '').toString(),
      dealerId: (map['dealerId'] ?? '').toString(),
      customerId: (map['customerId'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      system: (map['system'] ?? 'Powertrain').toString(),
      mediaUrl: map['mediaUrl']?.toString(),
    );
  }

  FaultEvent copyWith({
    String? faultId,
    String? vin,
    FaultSeverity? severity,
    String? dtcCode,
    FaultSource? source,
    FaultStatus? status,
    DateTime? createdAt,
    String? orgId,
    String? dealerId,
    String? customerId,
    String? description,
    String? system,
    String? mediaUrl,
  }) {
    return FaultEvent(
      faultId: faultId ?? this.faultId,
      vin: vin ?? this.vin,
      severity: severity ?? this.severity,
      dtcCode: dtcCode ?? this.dtcCode,
      source: source ?? this.source,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      orgId: orgId ?? this.orgId,
      dealerId: dealerId ?? this.dealerId,
      customerId: customerId ?? this.customerId,
      description: description ?? this.description,
      system: system ?? this.system,
      mediaUrl: mediaUrl ?? this.mediaUrl,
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
