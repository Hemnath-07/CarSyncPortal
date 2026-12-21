import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/user_role.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/portal_alert.dart';

class AlertsNotifier extends Notifier<List<PortalAlert>> {
  @override
  List<PortalAlert> build() {
    final now = DateTime.now();
    return [
      PortalAlert(
        id: 'alt-seed-01',
        title: 'Critical Fault Active — P0300',
        message:
            'VIN 1CSX9A419RA001201 (CarSync Aero X7 EV) triggered a cylinder misfire alert and is awaiting dealer acknowledgement.',
        level: AlertLevel.critical,
        createdAt: now.subtract(const Duration(minutes: 14)),
        targetRoles: const [UserRole.dealer, UserRole.owner],
        dealerId: 'dlr-apex-01',
        vin: '1CSX9A419RA001201',
        dtcCode: 'P0300',
        ticketId: 'TKT-9012',
      ),
      PortalAlert(
        id: 'alt-seed-02',
        title: 'SLA Escalation Breach — B1000',
        message:
            'Metro EV Hub missed the 30-min SLA window on VIN 1CSX9A419RA003310. Escalated to Company Owner queue.',
        level: AlertLevel.critical,
        createdAt: now.subtract(const Duration(minutes: 18)),
        targetRoles: const [UserRole.owner],
        dealerId: 'dlr-metro-02',
        vin: '1CSX9A419RA003310',
        dtcCode: 'B1000',
        ticketId: 'TKT-9010',
      ),
    ];
  }

  void pushAlert(PortalAlert alert) {
    state = [alert, ...state];
  }

  void dismissAlert(String id) {
    state = [
      for (final alert in state)
        if (alert.id == id) alert.copyWith(dismissed: true) else alert,
    ];
  }

  void restoreAll() {
    state = [
      for (final alert in state) alert.copyWith(dismissed: false),
    ];
  }
}

final alertsProvider =
    NotifierProvider<AlertsNotifier, List<PortalAlert>>(AlertsNotifier.new);

final visibleAlertsForCurrentUserProvider = Provider<List<PortalAlert>>((ref) {
  final user = ref.watch(currentUserProvider);
  final alerts = ref.watch(alertsProvider);
  if (user == null) return const [];

  return alerts.where((alert) {
    if (alert.dismissed) return false;
    if (!alert.targetRoles.contains(user.role)) return false;
    if (user.isDealer &&
        alert.dealerId != null &&
        user.dealerId != null &&
        alert.dealerId != user.dealerId) {
      return false;
    }
    return true;
  }).toList();
});
