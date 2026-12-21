import 'dart:async';

import '../../../data/demo_seed_data.dart';
import '../domain/fault_event.dart';
import 'fault_repository.dart';

class MockFaultRepository implements FaultRepository {
  MockFaultRepository()
      : _faults = List<FaultEvent>.from(DemoSeedData.faultEvents());

  final List<FaultEvent> _faults;
  final _controller = StreamController<List<FaultEvent>>.broadcast();

  @override
  Stream<List<FaultEvent>> watchFaults({
    required String orgId,
    String? dealerId,
    String? customerId,
  }) async* {
    yield _filter(orgId: orgId, dealerId: dealerId, customerId: customerId);
    yield* _controller.stream.map(
      (_) => _filter(orgId: orgId, dealerId: dealerId, customerId: customerId),
    );
  }

  @override
  Future<FaultEvent> logFaultEvent(FaultEvent fault) async {
    _faults.insert(0, fault);
    _controller.add(List<FaultEvent>.unmodifiable(_faults));
    return fault;
  }

  @override
  Future<void> updateFaultStatus({
    required String faultId,
    required FaultStatus status,
  }) async {
    final index = _faults.indexWhere((f) => f.faultId == faultId);
    if (index == -1) return;
    _faults[index] = _faults[index].copyWith(status: status);
    _controller.add(List<FaultEvent>.unmodifiable(_faults));
  }

  List<FaultEvent> _filter({
    required String orgId,
    String? dealerId,
    String? customerId,
  }) {
    final list = _faults.where((f) {
      if (f.orgId != orgId) return false;
      if (dealerId != null && dealerId.isNotEmpty && f.dealerId != dealerId) {
        return false;
      }
      if (customerId != null &&
          customerId.isNotEmpty &&
          f.customerId != customerId) {
        return false;
      }
      return true;
    }).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  void dispose() {
    _controller.close();
  }
}
