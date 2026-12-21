import 'package:car_sync_portal/features/auth/domain/user_role.dart';
import 'package:car_sync_portal/features/faults/domain/dtc_catalog.dart';
import 'package:car_sync_portal/features/faults/domain/fault_event.dart';
import 'package:car_sync_portal/features/tickets/domain/support_ticket.dart';
import 'package:car_sync_portal/features/vehicles/domain/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CarSyncPortal Domain Models', () {
    test('UserRole maps routes accurately', () {
      expect(UserRole.fromValue('owner').homeRoute, '/owner');
      expect(UserRole.fromValue('dealer').homeRoute, '/dealer');
      expect(UserRole.fromValue('customer').homeRoute, '/customer');
    });

    test('Vehicle warranty status evaluates expiry correctly', () {
      final active = Vehicle(
        vin: 'VIN-ACTIVE',
        orgId: 'org-1',
        dealerId: 'dlr-1',
        customerId: 'cust-1',
        model: 'CarSync Aero X7 EV',
        warrantyExpiry: DateTime.now().add(const Duration(days: 30)),
        lastHealthStatus: VehicleHealthStatus.healthy,
      );
      final expired = active.copyWith(
        vin: 'VIN-EXPIRED',
        warrantyExpiry: DateTime.now().subtract(const Duration(days: 1)),
      );

      expect(active.isWarrantyActive, isTrue);
      expect(expired.isWarrantyActive, isFalse);
    });

    test('FaultEvent serializes and deserializes cleanly', () {
      final original = FaultEvent(
        faultId: 'flt-test',
        vin: '1CSX9A419RA001201',
        orgId: 'org-1',
        dealerId: 'dlr-1',
        customerId: 'cust-1',
        severity: FaultSeverity.critical,
        dtcCode: 'P0300',
        source: FaultSource.obd,
        status: FaultStatus.open,
        createdAt: DateTime.utc(2026, 12, 21, 10, 0),
      );

      final roundTrip = FaultEvent.fromMap(original.toMap());
      expect(roundTrip.faultId, original.faultId);
      expect(roundTrip.severity, FaultSeverity.critical);
      expect(roundTrip.source, FaultSource.obd);
      expect(roundTrip.dtcCode, 'P0300');
    });

    test('SupportTicket detects SLA breach for unacknowledged critical tickets', () {
      final breached = SupportTicket(
        ticketId: 'TKT-1',
        faultId: 'flt-1',
        vin: 'VIN-1',
        customerId: 'cust-1',
        dealerId: 'dlr-1',
        orgId: 'org-1',
        severity: FaultSeverity.critical,
        dtcCode: 'B1000',
        title: 'ECU Fault',
        description: 'Checksum failure',
        status: TicketStatus.open,
        escalationFlag: false,
        slaDeadline: DateTime.now().subtract(const Duration(minutes: 5)),
        createdAt: DateTime.now().subtract(const Duration(minutes: 35)),
        updatedAt: DateTime.now().subtract(const Duration(minutes: 35)),
      );

      expect(breached.isSlaBreached, isTrue);
      expect(
        breached.copyWith(status: TicketStatus.acknowledged).isSlaBreached,
        isFalse,
      );
    });

    test('DtcCatalog contains core demo presets', () {
      expect(DtcCatalog.lookup('P0300')?.defaultSeverity, FaultSeverity.critical);
      expect(DtcCatalog.lookup('P0420')?.defaultSeverity, FaultSeverity.warning);
      expect(DtcCatalog.lookup('B1000')?.defaultSeverity, FaultSeverity.critical);
    });
  });
}
