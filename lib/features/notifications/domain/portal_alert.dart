import '../../auth/domain/user_role.dart';

enum AlertLevel { info, warning, critical }

class PortalAlert {
  const PortalAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.level,
    required this.createdAt,
    required this.targetRoles,
    this.dealerId,
    this.vin,
    this.dtcCode,
    this.ticketId,
    this.dismissed = false,
  });

  final String id;
  final String title;
  final String message;
  final AlertLevel level;
  final DateTime createdAt;
  final List<UserRole> targetRoles;
  final String? dealerId;
  final String? vin;
  final String? dtcCode;
  final String? ticketId;
  final bool dismissed;

  PortalAlert copyWith({bool? dismissed}) {
    return PortalAlert(
      id: id,
      title: title,
      message: message,
      level: level,
      createdAt: createdAt,
      targetRoles: targetRoles,
      dealerId: dealerId,
      vin: vin,
      dtcCode: dtcCode,
      ticketId: ticketId,
      dismissed: dismissed ?? this.dismissed,
    );
  }
}
