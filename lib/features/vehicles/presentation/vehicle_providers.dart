import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories_provider.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/dealer.dart';
import '../domain/organization.dart';
import '../domain/vehicle.dart';

final organizationProvider = FutureProvider<Organization?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(vehicleRepositoryProvider).fetchOrganization(user.orgId);
});

final dealersStreamProvider = StreamProvider<List<Dealer>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(vehicleRepositoryProvider).watchDealers(user.orgId);
});

final vehiclesStreamProvider = StreamProvider<List<Vehicle>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);

  return ref.watch(vehicleRepositoryProvider).watchVehicles(
        orgId: user.orgId,
        dealerId: user.isDealer ? user.dealerId : null,
        customerId: user.isCustomer ? (user.customerId ?? user.id) : null,
      );
});

/// Always provides the org-wide vehicle list for simulations or owner lookups.
final allVehiclesStreamProvider = StreamProvider<List<Vehicle>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(vehicleRepositoryProvider).watchVehicles(orgId: user.orgId);
});

final dealerLookupProvider = Provider<Map<String, Dealer>>((ref) {
  final dealers = ref.watch(dealersStreamProvider).valueOrNull ?? const [];
  return {for (final d in dealers) d.dealerId: d};
});

final vehicleLookupProvider = Provider<Map<String, Vehicle>>((ref) {
  final vehicles = ref.watch(allVehiclesStreamProvider).valueOrNull ?? const [];
  return {for (final v in vehicles) v.vin: v};
});
