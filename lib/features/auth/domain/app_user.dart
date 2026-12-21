import 'user_role.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.orgId,
    this.dealerId,
    this.customerId,
    this.phone,
  });

  final String id;
  final String email;
  final String displayName;
  final UserRole role;
  final String orgId;
  final String? dealerId;
  final String? customerId;
  final String? phone;

  bool get isOwner => role == UserRole.owner;
  bool get isDealer => role == UserRole.dealer;
  bool get isCustomer => role == UserRole.customer;

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'role': role.value,
      'orgId': orgId,
      'dealerId': dealerId,
      'customerId': customerId,
      'phone': phone,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map, {String? id}) {
    return AppUser(
      id: (id ?? map['id'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      displayName: (map['displayName'] ?? 'User').toString(),
      role: UserRole.fromValue(map['role']?.toString()),
      orgId: (map['orgId'] ?? 'org-carsync-01').toString(),
      dealerId: map['dealerId']?.toString(),
      customerId: map['customerId']?.toString(),
      phone: map['phone']?.toString(),
    );
  }

  AppUser copyWith({
    String? id,
    String? email,
    String? displayName,
    UserRole? role,
    String? orgId,
    String? dealerId,
    String? customerId,
    String? phone,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      orgId: orgId ?? this.orgId,
      dealerId: dealerId ?? this.dealerId,
      customerId: customerId ?? this.customerId,
      phone: phone ?? this.phone,
    );
  }
}
