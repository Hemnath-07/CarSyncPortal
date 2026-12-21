enum UserRole {
  owner('owner', 'Company Owner', '/owner'),
  dealer('dealer', 'Dealer', '/dealer'),
  customer('customer', 'Customer', '/customer');

  const UserRole(this.value, this.label, this.homeRoute);

  final String value;
  final String label;
  final String homeRoute;

  static UserRole fromValue(String? raw) {
    return UserRole.values.firstWhere(
      (role) => role.value == raw?.toLowerCase(),
      orElse: () => UserRole.customer,
    );
  }
}
