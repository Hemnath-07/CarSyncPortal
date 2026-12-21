import 'dart:async';

import '../../../data/demo_seed_data.dart';
import '../domain/dealer.dart';
import '../domain/organization.dart';
import '../domain/vehicle.dart';
import 'vehicle_repository.dart';

class MockVehicleRepository implements VehicleRepository {
  MockVehicleRepository()
      : _organization = DemoSeedData.organization(),
        _dealers = List<Dealer>.from(DemoSeedData.dealers()),
        _vehicles = List<Vehicle>.from(DemoSeedData.vehicles());

  final Organization _organization;
  final List<Dealer> _dealers;
  final List<Vehicle> _vehicles;

  final _vehiclesController = StreamController<List<Vehicle>>.broadcast();
  final _dealersController = StreamController<List<Dealer>>.broadcast();

  @override
  Future<Organization?> fetchOrganization(String orgId) async => _organization;

  @override
  Stream<List<Dealer>> watchDealers(String orgId) async* {
    yield List<Dealer>.unmodifiable(_dealers);
    yield* _dealersController.stream;
  }

  @override
  Stream<List<Vehicle>> watchVehicles({
    required String orgId,
    String? dealerId,
    String? customerId,
  }) async* {
    yield _filter(orgId: orgId, dealerId: dealerId, customerId: customerId);
    yield* _vehiclesController.stream.map(
      (_) => _filter(orgId: orgId, dealerId: dealerId, customerId: customerId),
    );
  }

  @override
  Future<void> updateVehicleHealth({
    required String vin,
    required VehicleHealthStatus status,
    String? lastDtcCode,
  }) async {
    final index = _vehicles.indexWhere((v) => v.vin == vin);
    if (index == -1) return;
    _vehicles[index] = _vehicles[index].copyWith(
      lastHealthStatus: status,
      lastDtcCode: lastDtcCode ?? _vehicles[index].lastDtcCode,
    );
    _vehiclesController.add(List<Vehicle>.unmodifiable(_vehicles));
  }

  List<Vehicle> _filter({
    required String orgId,
    String? dealerId,
    String? customerId,
  }) {
    return _vehicles.where((v) {
      if (v.orgId != orgId) return false;
      if (dealerId != null && dealerId.isNotEmpty && v.dealerId != dealerId) {
        return false;
      }
      if (customerId != null &&
          customerId.isNotEmpty &&
          v.customerId != customerId) {
        return false;
      }
      return true;
    }).toList();
  }

  void dispose() {
    _vehiclesController.close();
    _dealersController.close();
  }
}
