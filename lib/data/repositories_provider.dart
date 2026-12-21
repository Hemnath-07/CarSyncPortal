import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/firebase_auth_repository.dart';
import '../features/auth/data/mock_auth_repository.dart';
import '../features/faults/data/fault_repository.dart';
import '../features/faults/data/firebase_fault_repository.dart';
import '../features/faults/data/mock_fault_repository.dart';
import '../features/tickets/data/firebase_ticket_repository.dart';
import '../features/tickets/data/mock_ticket_repository.dart';
import '../features/tickets/data/ticket_repository.dart';
import '../features/vehicles/data/firebase_vehicle_repository.dart';
import '../features/vehicles/data/mock_vehicle_repository.dart';
import '../features/vehicles/data/vehicle_repository.dart';
import 'demo_mode_provider.dart';

final _mockAuthRepositoryProvider = Provider<MockAuthRepository>((ref) {
  final repo = MockAuthRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final _mockVehicleRepositoryProvider = Provider<MockVehicleRepository>((ref) {
  final repo = MockVehicleRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final _mockFaultRepositoryProvider = Provider<MockFaultRepository>((ref) {
  final repo = MockFaultRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final _mockTicketRepositoryProvider = Provider<MockTicketRepository>((ref) {
  final repo = MockTicketRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  if (isDemo) {
    return ref.watch(_mockAuthRepositoryProvider);
  }
  return FirebaseAuthRepository();
});

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  if (isDemo) {
    return ref.watch(_mockVehicleRepositoryProvider);
  }
  return FirebaseVehicleRepository();
});

final faultRepositoryProvider = Provider<FaultRepository>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  if (isDemo) {
    return ref.watch(_mockFaultRepositoryProvider);
  }
  return FirebaseFaultRepository();
});

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  if (isDemo) {
    return ref.watch(_mockTicketRepositoryProvider);
  }
  return FirebaseTicketRepository();
});
