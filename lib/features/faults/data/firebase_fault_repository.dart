import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/fault_event.dart';
import 'fault_repository.dart';

class FirebaseFaultRepository implements FaultRepository {
  FirebaseFaultRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Stream<List<FaultEvent>> watchFaults({
    required String orgId,
    String? dealerId,
    String? customerId,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(AppConstants.faultEventsCollection)
        .where('orgId', isEqualTo: orgId);

    if (dealerId != null && dealerId.isNotEmpty) {
      query = query.where('dealerId', isEqualTo: dealerId);
    }
    if (customerId != null && customerId.isNotEmpty) {
      query = query.where('customerId', isEqualTo: customerId);
    }

    return query.orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs
              .map((doc) => FaultEvent.fromMap(doc.data(), id: doc.id))
              .toList(),
        );
  }

  @override
  Future<FaultEvent> logFaultEvent(FaultEvent fault) async {
    await _firestore
        .collection(AppConstants.faultEventsCollection)
        .doc(fault.faultId)
        .set({
      ...fault.toMap(),
      'createdAt': Timestamp.fromDate(fault.createdAt),
    });
    return fault;
  }

  @override
  Future<void> updateFaultStatus({
    required String faultId,
    required FaultStatus status,
  }) async {
    await _firestore
        .collection(AppConstants.faultEventsCollection)
        .doc(faultId)
        .update({'status': status.value});
  }
}
