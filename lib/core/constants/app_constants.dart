class AppConstants {
  AppConstants._();

  static const String appName = 'CarSyncPortal';
  static const String appTagline = 'Connected-Car Diagnostic & Support Portal';

  /// Default escalation window for unacknowledged critical faults.
  static const Duration criticalSlaDuration = Duration(minutes: 30);

  /// Responsive layout breakpoints.
  static const double tabletBreakpoint = 720;
  static const double desktopBreakpoint = 1100;

  /// Available Firestore collection names.
  static const String organizationsCollection = 'organizations';
  static const String dealersCollection = 'dealers';
  static const String vehiclesCollection = 'vehicles';
  static const String faultEventsCollection = 'faultEvents';
  static const String supportTicketsCollection = 'supportTickets';
  static const String usersCollection = 'users';

  /// Sample technicians used in dealer assignment dropdowns.
  static const List<Map<String, String>> dealerTechnicians = [
    {'id': 'tech-01', 'name': 'Alex Rivera', 'specialty': 'Powertrain & OBD'},
    {'id': 'tech-02', 'name': 'Priya Nair', 'specialty': 'EV Battery & BMS'},
    {'id': 'tech-03', 'name': 'Marcus Chen', 'specialty': 'Body & Electronics'},
    {'id': 'tech-04', 'name': 'Sofia Morales', 'specialty': 'Chassis & ADAS'},
  ];

  /// Service booking time slots.
  static const List<String> availableTimeSlots = [
    '09:00 AM',
    '10:30 AM',
    '01:00 PM',
    '02:30 PM',
    '04:00 PM',
  ];
}
