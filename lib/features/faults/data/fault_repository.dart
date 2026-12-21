import '../domain/fault_event.dart';

abstract class FaultRepository {
  Stream<List<FaultEvent>> watchFaults({
    required String orgId,
    String? dealerId,
    String? customerId,
  });

  Future<FaultEvent> logFaultEvent(FaultEvent fault);

  Future<void> updateFaultStatus({
    required String faultId,
    required FaultStatus status,
  });
}
