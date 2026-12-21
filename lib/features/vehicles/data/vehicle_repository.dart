import '../domain/dealer.dart';
import '../domain/organization.dart';
import '../domain/vehicle.dart';

abstract class VehicleRepository {
  Future<Organization?> fetchOrganization(String orgId);

  Stream<List<Dealer>> watchDealers(String orgId);

  Stream<List<Vehicle>> watchVehicles({
    required String orgId,
    String? dealerId,
    String? customerId,
  });

  Future<void> updateVehicleHealth({
    required String vin,
    required VehicleHealthStatus status,
    String? lastDtcCode,
  });
}
