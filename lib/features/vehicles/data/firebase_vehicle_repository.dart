import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/dealer.dart';
import '../domain/organization.dart';
import '../domain/vehicle.dart';
import 'vehicle_repository.dart';

class FirebaseVehicleRepository implements VehicleRepository {
  FirebaseVehicleRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<Organization?> fetchOrganization(String orgId) async {
    final doc = await _firestore
        .collection(AppConstants.organizationsCollection)
        .doc(orgId)
        .get();
    final data = doc.data();
    if (data == null) return null;
    return Organization.fromMap(data, id: doc.id);
  }

  @override
  Stream<List<Dealer>> watchDealers(String orgId) {
    return _firestore
        .collection(AppConstants.dealersCollection)
        .where('orgId', isEqualTo: orgId)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => Dealer.fromMap(doc.data(), id: doc.id))
              .toList(),
        );
  }

  @override
  Stream<List<Vehicle>> watchVehicles({
    required String orgId,
    String? dealerId,
    String? customerId,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(AppConstants.vehiclesCollection)
        .where('orgId', isEqualTo: orgId);

    if (dealerId != null && dealerId.isNotEmpty) {
      query = query.where('dealerId', isEqualTo: dealerId);
    }
    if (customerId != null && customerId.isNotEmpty) {
      query = query.where('customerId', isEqualTo: customerId);
    }

    return query.snapshots().map(
          (snap) => snap.docs
              .map((doc) => Vehicle.fromMap(doc.data(), id: doc.id))
              .toList(),
        );
  }

  @override
  Future<void> updateVehicleHealth({
    required String vin,
    required VehicleHealthStatus status,
    String? lastDtcCode,
  }) async {
    final updates = <String, dynamic>{
      'lastHealthStatus': status.value,
      if (lastDtcCode != null) 'lastDtcCode': lastDtcCode,
    };
    await _firestore
        .collection(AppConstants.vehiclesCollection)
        .doc(vin)
        .update(updates);
  }
}
